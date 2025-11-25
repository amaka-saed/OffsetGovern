;; title: OffsetGovern
;; version: 1.0.0
;; summary: Decentralized governance of carbon credit standards and project approvals
;; description: This contract enables decentralized governance for carbon credit standards
;; and project approval processes through a voting mechanism.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_PARAMS (err u103))
(define-constant ERR_VOTING_ENDED (err u104))
(define-constant ERR_VOTING_ACTIVE (err u105))
(define-constant ERR_ALREADY_VOTED (err u106))
(define-constant ERR_INSUFFICIENT_VOTES (err u107))
(define-constant ERR_NOT_APPROVED (err u108))

;; Voting thresholds
(define-constant QUORUM_PERCENTAGE u50) ;; 50% quorum required
(define-constant APPROVAL_THRESHOLD u66) ;; 66% approval required

;; data vars
;;
(define-data-var proposal-nonce uint u0)
(define-data-var project-nonce uint u0)
(define-data-var standard-nonce uint u0)
(define-data-var voting-period uint u1440) ;; ~10 days in blocks (assuming 10 min blocks)

;; data maps
;;

;; Carbon Credit Standards
(define-map standards
    uint
    {
        name: (string-ascii 50),
        description: (string-utf8 500),
        criteria: (string-utf8 1000),
        proposer: principal,
        status: (string-ascii 20),
        approved-at: (optional uint),
        created-at: uint
    }
)

;; Carbon Offset Projects
(define-map projects
    uint
    {
        name: (string-ascii 100),
        description: (string-utf8 500),
        location: (string-ascii 100),
        project-type: (string-ascii 50),
        estimated-credits: uint,
        standard-id: uint,
        owner: principal,
        status: (string-ascii 20),
        approved-at: (optional uint),
        created-at: uint
    }
)

;; Governance Proposals
(define-map proposals
    uint
    {
        proposal-type: (string-ascii 20), ;; "standard" or "project"
        target-id: uint,
        proposer: principal,
        votes-for: uint,
        votes-against: uint,
        start-block: uint,
        end-block: uint,
        executed: bool,
        passed: bool
    }
)

;; Voting Power (governance token balance)
(define-map voting-power principal uint)

;; Track votes per proposal per voter
(define-map votes { proposal-id: uint, voter: principal } { vote: bool, power: uint })

;; Governance Members
(define-map governance-members principal bool)

;; public functions
;;

;; Initialize voting power for governance members
(define-public (grant-voting-power (member principal) (power uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (> power u0) ERR_INVALID_PARAMS)
        (ok (map-set voting-power member power))
    )
)

;; Add governance member
(define-public (add-governance-member (member principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok (map-set governance-members member true))
    )
)

;; Remove governance member
(define-public (remove-governance-member (member principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok (map-set governance-members member false))
    )
)

;; Propose a new carbon credit standard
(define-public (propose-standard
    (name (string-ascii 50))
    (description (string-utf8 500))
    (criteria (string-utf8 1000)))
    (let
        (
            (standard-id (var-get standard-nonce))
            (proposal-id (var-get proposal-nonce))
        )
        (asserts! (is-governance-member tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> (len name) u0) ERR_INVALID_PARAMS)

        ;; Create standard
        (map-set standards standard-id {
            name: name,
            description: description,
            criteria: criteria,
            proposer: tx-sender,
            status: "pending",
            approved-at: none,
            created-at: stacks-block-height
        })

        ;; Create proposal
        (map-set proposals proposal-id {
            proposal-type: "standard",
            target-id: standard-id,
            proposer: tx-sender,
            votes-for: u0,
            votes-against: u0,
            start-block: stacks-block-height,
            end-block: (+ stacks-block-height (var-get voting-period)),
            executed: false,
            passed: false
        })

        (var-set standard-nonce (+ standard-id u1))
        (var-set proposal-nonce (+ proposal-id u1))
        (ok proposal-id)
    )
)

;; Submit a project for approval
(define-public (submit-project
    (name (string-ascii 100))
    (description (string-utf8 500))
    (location (string-ascii 100))
    (project-type (string-ascii 50))
    (estimated-credits uint)
    (standard-id uint))
    (let
        (
            (project-id (var-get project-nonce))
            (proposal-id (var-get proposal-nonce))
            (standard-info (map-get? standards standard-id))
        )
        (asserts! (is-some standard-info) ERR_NOT_FOUND)
        (asserts! (is-eq (get status (unwrap-panic standard-info)) "approved") ERR_NOT_APPROVED)
        (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
        (asserts! (> estimated-credits u0) ERR_INVALID_PARAMS)

        ;; Create project
        (map-set projects project-id {
            name: name,
            description: description,
            location: location,
            project-type: project-type,
            estimated-credits: estimated-credits,
            standard-id: standard-id,
            owner: tx-sender,
            status: "pending",
            approved-at: none,
            created-at: stacks-block-height
        })

        ;; Create proposal
        (map-set proposals proposal-id {
            proposal-type: "project",
            target-id: project-id,
            proposer: tx-sender,
            votes-for: u0,
            votes-against: u0,
            start-block: stacks-block-height,
            end-block: (+ stacks-block-height (var-get voting-period)),
            executed: false,
            passed: false
        })

        (var-set project-nonce (+ project-id u1))
        (var-set proposal-nonce (+ proposal-id u1))
        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR_NOT_FOUND))
            (voter-power (default-to u0 (map-get? voting-power tx-sender)))
            (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
        )
        (asserts! (is-governance-member tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> voter-power u0) ERR_UNAUTHORIZED)
        (asserts! (is-none existing-vote) ERR_ALREADY_VOTED)
        (asserts! (<= stacks-block-height (get end-block proposal)) ERR_VOTING_ENDED)
        (asserts! (not (get executed proposal)) ERR_VOTING_ENDED)

        ;; Record vote
        (map-set votes
            { proposal-id: proposal-id, voter: tx-sender }
            { vote: vote-for, power: voter-power }
        )

        ;; Update proposal vote counts
        (if vote-for
            (map-set proposals proposal-id
                (merge proposal { votes-for: (+ (get votes-for proposal) voter-power) }))
            (map-set proposals proposal-id
                (merge proposal { votes-against: (+ (get votes-against proposal) voter-power) }))
        )

        (ok true)
    )
)

;; Execute proposal after voting period
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR_NOT_FOUND))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (total-power (get-total-voting-power))
        )
        (asserts! (> stacks-block-height (get end-block proposal)) ERR_VOTING_ACTIVE)
        (asserts! (not (get executed proposal)) ERR_ALREADY_EXISTS)

        ;; Check quorum
        (asserts! (>= (* total-votes u100) (* total-power QUORUM_PERCENTAGE)) ERR_INSUFFICIENT_VOTES)

        ;; Check if passed
        (let
            (
                (passed (>= (* (get votes-for proposal) u100) (* total-votes APPROVAL_THRESHOLD)))
            )
            ;; Update proposal
            (map-set proposals proposal-id
                (merge proposal { executed: true, passed: passed }))

            ;; Update target status if passed
            (if passed
                (if (is-eq (get proposal-type proposal) "standard")
                    (update-standard-status (get target-id proposal) "approved")
                    (update-project-status (get target-id proposal) "approved")
                )
                (if (is-eq (get proposal-type proposal) "standard")
                    (update-standard-status (get target-id proposal) "rejected")
                    (update-project-status (get target-id proposal) "rejected")
                )
            )

            (ok passed)
        )
    )
)

;; Update voting period
(define-public (set-voting-period (new-period uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (> new-period u0) ERR_INVALID_PARAMS)
        (ok (var-set voting-period new-period))
    )
)

;; read only functions
;;

;; Get standard details
(define-read-only (get-standard (standard-id uint))
    (map-get? standards standard-id)
)

;; Get project details
(define-read-only (get-project (project-id uint))
    (map-get? projects project-id)
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get voting power
(define-read-only (get-voting-power (member principal))
    (default-to u0 (map-get? voting-power member))
)

;; Check if address is governance member
(define-read-only (is-governance-member (member principal))
    (default-to false (map-get? governance-members member))
)

;; Get vote for a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get current nonces
(define-read-only (get-proposal-nonce)
    (var-get proposal-nonce)
)

(define-read-only (get-project-nonce)
    (var-get project-nonce)
)

(define-read-only (get-standard-nonce)
    (var-get standard-nonce)
)

(define-read-only (get-voting-period)
    (var-get voting-period)
)

;; Calculate total voting power (approximation - in production would track this better)
(define-read-only (get-total-voting-power)
    u1000 ;; Placeholder - in production, track this properly
)

;; private functions
;;

;; Update standard status
(define-private (update-standard-status (standard-id uint) (new-status (string-ascii 20)))
    (match (map-get? standards standard-id)
        standard
        (begin
            (map-set standards standard-id
                (merge standard {
                    status: new-status,
                    approved-at: (if (is-eq new-status "approved") (some stacks-block-height) none)
                }))
            true
        )
        false
    )
)

;; Update project status
(define-private (update-project-status (project-id uint) (new-status (string-ascii 20)))
    (match (map-get? projects project-id)
        project
        (begin
            (map-set projects project-id
                (merge project {
                    status: new-status,
                    approved-at: (if (is-eq new-status "approved") (some stacks-block-height) none)
                }))
            true
        )
        false
    )
)
