# OffsetGovern

A decentralized governance smart contract for carbon credit standards and project approval processes built on the Stacks blockchain using Clarity.

## Overview

OffsetGovern enables transparent, community-driven governance for carbon offset projects and carbon credit standards. Through a voting mechanism with configurable quorum and approval thresholds, governance members can propose, vote on, and approve carbon credit standards and offset projects in a decentralized manner.

## Features

- **Carbon Credit Standards Management**: Propose and vote on carbon credit standards with detailed criteria and descriptions
- **Project Approval System**: Submit carbon offset projects for governance approval with comprehensive project details
- **Decentralized Voting**: Token-weighted voting system with configurable voting periods
- **Governance Membership**: Controlled access for governance participants with customizable voting power
- **Quorum Requirements**: Built-in 50% quorum requirement ensures sufficient participation
- **Approval Thresholds**: 66% approval threshold for passing proposals
- **Transparent Execution**: Automated proposal execution after voting period ends
- **Audit Trail**: Complete on-chain tracking of all proposals, votes, and approvals

## Technical Specifications

### Blockchain
- **Platform**: Stacks Blockchain
- **Language**: Clarity v3
- **Epoch**: Latest

### Governance Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| Quorum Percentage | 50% | Minimum participation required for valid vote |
| Approval Threshold | 66% | Minimum approval percentage to pass proposal |
| Default Voting Period | 1440 blocks | Approximately 10 days (10-minute blocks) |

### Data Structures

#### Standards
- Name (ASCII, max 50 characters)
- Description (UTF-8, max 500 characters)
- Criteria (UTF-8, max 1000 characters)
- Proposer address
- Status (pending/approved/rejected)
- Timestamps

#### Projects
- Name (ASCII, max 100 characters)
- Description (UTF-8, max 500 characters)
- Location (ASCII, max 100 characters)
- Project Type (ASCII, max 50 characters)
- Estimated Credits (uint)
- Standard ID reference
- Owner address
- Status (pending/approved/rejected)
- Timestamps

#### Proposals
- Proposal Type (standard/project)
- Target ID
- Vote counts (for/against)
- Voting period (start/end blocks)
- Execution status
- Pass/fail result

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR_UNAUTHORIZED | Caller lacks required permissions |
| u101 | ERR_NOT_FOUND | Requested resource does not exist |
| u102 | ERR_ALREADY_EXISTS | Resource already exists or action already taken |
| u103 | ERR_INVALID_PARAMS | Invalid input parameters |
| u104 | ERR_VOTING_ENDED | Voting period has concluded |
| u105 | ERR_VOTING_ACTIVE | Voting period still in progress |
| u106 | ERR_ALREADY_VOTED | Voter has already cast their vote |
| u107 | ERR_INSUFFICIENT_VOTES | Quorum not met |
| u108 | ERR_NOT_APPROVED | Referenced standard not approved |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd OffsetGovern
```

2. Navigate to the contract directory:
```bash
cd OffsetGovern_contract
```

3. Verify installation:
```bash
clarinet --version
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run the console:
```bash
clarinet console
```

## Usage Examples

### Initialize Governance Members

```clarity
;; Add a governance member (contract owner only)
(contract-call? .OffsetGovern add-governance-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Grant voting power to the member
(contract-call? .OffsetGovern grant-voting-power 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u100)
```

### Propose a Carbon Credit Standard

```clarity
(contract-call? .OffsetGovern propose-standard
    "VCS-2024"
    u"Verified Carbon Standard for forestry projects"
    u"Criteria: 1) Third-party verification required, 2) Additionality must be proven, 3) Permanence guaranteed for 100 years, 4) No double-counting mechanisms"
)
;; Returns: (ok u0) - proposal ID 0
```

### Vote on a Proposal

```clarity
;; Vote in favor of proposal ID 0
(contract-call? .OffsetGovern vote u0 true)

;; Vote against proposal ID 0
(contract-call? .OffsetGovern vote u0 false)
```

### Execute a Proposal

```clarity
;; Execute proposal after voting period ends
(contract-call? .OffsetGovern execute-proposal u0)
;; Returns: (ok true) if passed, (ok false) if rejected
```

### Submit a Carbon Offset Project

```clarity
(contract-call? .OffsetGovern submit-project
    "Amazon Rainforest Conservation"
    u"Protection of 10,000 hectares of primary rainforest in Brazil"
    "Para, Brazil"
    "Forest Conservation"
    u50000  ;; 50,000 estimated carbon credits
    u0      ;; Standard ID (must be approved)
)
;; Returns: (ok u1) - proposal ID 1
```

### Query Contract State

```clarity
;; Get standard details
(contract-call? .OffsetGovern get-standard u0)

;; Get project details
(contract-call? .OffsetGovern get-project u0)

;; Get proposal details
(contract-call? .OffsetGovern get-proposal u0)

;; Check voting power
(contract-call? .OffsetGovern get-voting-power 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Check governance membership
(contract-call? .OffsetGovern is-governance-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get vote details
(contract-call? .OffsetGovern get-vote u0 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**grant-voting-power**
```clarity
(grant-voting-power (member principal) (power uint))
```
Grants voting power to a governance member. Only callable by contract owner.
- Parameters:
  - `member`: Principal address of the governance member
  - `power`: Amount of voting power to grant (must be > 0)
- Returns: `(ok bool)`

**add-governance-member**
```clarity
(add-governance-member (member principal))
```
Adds a new governance member. Only callable by contract owner.
- Parameters:
  - `member`: Principal address to add as governance member
- Returns: `(ok bool)`

**remove-governance-member**
```clarity
(remove-governance-member (member principal))
```
Removes a governance member. Only callable by contract owner.
- Parameters:
  - `member`: Principal address to remove from governance
- Returns: `(ok bool)`

**set-voting-period**
```clarity
(set-voting-period (new-period uint))
```
Updates the voting period for future proposals. Only callable by contract owner.
- Parameters:
  - `new-period`: New voting period in blocks (must be > 0)
- Returns: `(ok bool)`

#### Governance Functions

**propose-standard**
```clarity
(propose-standard (name (string-ascii 50)) (description (string-utf8 500)) (criteria (string-utf8 1000)))
```
Proposes a new carbon credit standard. Creates both the standard and associated proposal. Only callable by governance members.
- Parameters:
  - `name`: Standard name (1-50 ASCII characters)
  - `description`: Standard description (max 500 UTF-8 characters)
  - `criteria`: Detailed criteria for the standard (max 1000 UTF-8 characters)
- Returns: `(ok uint)` - proposal ID

**submit-project**
```clarity
(submit-project (name (string-ascii 100)) (description (string-utf8 500)) (location (string-ascii 100)) (project-type (string-ascii 50)) (estimated-credits uint) (standard-id uint))
```
Submits a carbon offset project for approval. Creates both the project and associated proposal. Requires reference to an approved standard.
- Parameters:
  - `name`: Project name (1-100 ASCII characters)
  - `description`: Project description (max 500 UTF-8 characters)
  - `location`: Geographic location (max 100 ASCII characters)
  - `project-type`: Type of offset project (max 50 ASCII characters)
  - `estimated-credits`: Estimated carbon credits to be generated (must be > 0)
  - `standard-id`: ID of approved standard to use
- Returns: `(ok uint)` - proposal ID

**vote**
```clarity
(vote (proposal-id uint) (vote-for bool))
```
Casts a vote on an active proposal. Voting power is automatically applied. Only callable by governance members with voting power during the voting period.
- Parameters:
  - `proposal-id`: ID of the proposal to vote on
  - `vote-for`: `true` to vote in favor, `false` to vote against
- Returns: `(ok bool)`

**execute-proposal**
```clarity
(execute-proposal (proposal-id uint))
```
Executes a proposal after the voting period ends. Checks quorum and approval thresholds, then updates the target resource status.
- Parameters:
  - `proposal-id`: ID of the proposal to execute
- Returns: `(ok bool)` - `true` if passed, `false` if rejected

### Read-Only Functions

**get-standard**
```clarity
(get-standard (standard-id uint))
```
Retrieves standard details by ID.
- Returns: `(optional {name, description, criteria, proposer, status, approved-at, created-at})`

**get-project**
```clarity
(get-project (project-id uint))
```
Retrieves project details by ID.
- Returns: `(optional {name, description, location, project-type, estimated-credits, standard-id, owner, status, approved-at, created-at})`

**get-proposal**
```clarity
(get-proposal (proposal-id uint))
```
Retrieves proposal details by ID.
- Returns: `(optional {proposal-type, target-id, proposer, votes-for, votes-against, start-block, end-block, executed, passed})`

**get-voting-power**
```clarity
(get-voting-power (member principal))
```
Returns the voting power of a governance member.
- Returns: `uint`

**is-governance-member**
```clarity
(is-governance-member (member principal))
```
Checks if an address is a governance member.
- Returns: `bool`

**get-vote**
```clarity
(get-vote (proposal-id uint) (voter principal))
```
Retrieves vote details for a specific voter on a proposal.
- Returns: `(optional {vote, power})`

**get-proposal-nonce**
```clarity
(get-proposal-nonce)
```
Returns the next proposal ID to be used.
- Returns: `uint`

**get-project-nonce**
```clarity
(get-project-nonce)
```
Returns the next project ID to be used.
- Returns: `uint`

**get-standard-nonce**
```clarity
(get-standard-nonce)
```
Returns the next standard ID to be used.
- Returns: `uint`

**get-voting-period**
```clarity
(get-voting-period)
```
Returns the current voting period in blocks.
- Returns: `uint`

**get-total-voting-power**
```clarity
(get-total-voting-power)
```
Returns the total voting power in the system. Currently returns a placeholder value (u1000).
- Returns: `uint`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `OffsetGovern_contract/settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p ./deployments/testnet.devnet-plan.yaml
```

3. Verify deployment:
```bash
clarinet deployments check -p ./deployments/testnet.devnet-plan.yaml
```

### Mainnet Deployment

1. Configure mainnet settings in `OffsetGovern_contract/settings/Mainnet.toml`

2. Review the deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Setup

After deployment, the contract owner should:

1. Add initial governance members:
```clarity
(contract-call? .OffsetGovern add-governance-member '<member-address>)
```

2. Grant voting power to members:
```clarity
(contract-call? .OffsetGovern grant-voting-power '<member-address> u<power-amount>)
```

3. Optionally adjust the voting period:
```clarity
(contract-call? .OffsetGovern set-voting-period u<blocks>)
```

## Security Considerations

### Access Control

- **Contract Owner Privileges**: The contract owner (deployer) has exclusive rights to:
  - Add/remove governance members
  - Grant voting power
  - Modify voting period

  Ensure the deploying address is secured with multi-signature or DAO control for production use.

### Voting Security

- **One Vote Per Member**: Each governance member can vote only once per proposal
- **No Vote Changes**: Votes cannot be changed after submission
- **Voting Power Fixed**: Voting power is fixed at the time of vote casting
- **Time-Bound Voting**: Proposals have strict start and end blocks

### Validation Checks

- All public functions include input validation
- Proposals must reference approved standards
- Execution only possible after voting period ends
- Quorum and approval thresholds enforced automatically

### Known Limitations

1. **Total Voting Power**: Currently uses a placeholder value (u1000). For production, implement dynamic tracking of total voting power.

2. **Vote Enumeration**: The contract does not provide enumeration of all votes or proposals. Consider implementing indexing for UI purposes.

3. **Proposal Cancellation**: No mechanism exists to cancel proposals before voting completes.

4. **Voting Power Changes**: Voting power changes do not affect already-cast votes.

### Best Practices

- Conduct thorough testing on testnet before mainnet deployment
- Implement a gradual rollout with limited initial governance membership
- Monitor proposal execution and voting patterns
- Consider implementing a time-lock mechanism for critical changes
- Use multi-signature control for contract owner functions
- Regularly audit governance member list and voting power distribution
- Document all standards and projects thoroughly off-chain

### Audit Recommendations

Before production deployment, consider professional auditing focusing on:
- Access control mechanisms
- Vote counting logic
- Proposal execution flow
- Integer overflow/underflow scenarios
- Reentrancy protections (if applicable)
- Edge cases in status transitions

## Testing

### Run Tests

```bash
cd OffsetGovern_contract
clarinet test
```

### Interactive Testing

```bash
clarinet console
```

Example test sequence:
```clarity
;; Setup
(contract-call? .OffsetGovern add-governance-member tx-sender)
(contract-call? .OffsetGovern grant-voting-power tx-sender u100)

;; Propose standard
(contract-call? .OffsetGovern propose-standard "TEST-STD" u"Test standard" u"Test criteria")

;; Vote on proposal
(contract-call? .OffsetGovern vote u0 true)

;; Check proposal status
(contract-call? .OffsetGovern get-proposal u0)
```

## Contributing

Contributions are welcome! Please ensure:
- All functions are properly documented
- Code follows Clarity best practices
- Tests are included for new features
- Security implications are considered and documented

## License

This project is provided as-is for educational and development purposes. Please review and add appropriate licensing terms before production use.

## Support

For issues, questions, or contributions, please refer to the project repository or contact the development team.

## Version History

- **v1.0.0** - Initial release
  - Carbon credit standard governance
  - Project approval system
  - Token-weighted voting mechanism
  - Configurable governance parameters
