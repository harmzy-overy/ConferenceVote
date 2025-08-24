# ConferenceVote

A decentralized voting system smart contract for conference speaker and topic selection built on the Stacks blockchain using Clarity.

## Overview

ConferenceVote enables conference organizers to create transparent, democratic voting sessions for speakers and topics. Community members can participate in the selection process through secure, blockchain-based voting that prevents double voting and ensures fair results.

## Features

- **Conference Management**: Create and manage conference voting sessions with customizable voting periods
- **Dual Proposal Types**: Support for both speaker and topic proposals
- **Democratic Voting**: Community-driven selection process with transparent vote counting
- **Anti-Fraud Protection**: Robust double-voting prevention mechanisms
- **Time-Controlled Voting**: Configurable voting start and end periods
- **Organizer Controls**: Conference creators can close voting sessions
- **Vote Tracking**: Complete audit trail of all votes and participation
- **Ownership Transfer**: Contract ownership can be transferred to new administrators

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Testing Framework**: Vitest with Clarinet SDK

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) - Stacks smart contract development tool
- Node.js 18+ and npm/yarn
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ConferenceVote
```

2. Navigate to the contract directory:
```bash
cd ConferenceVote_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Creating a Conference

```clarity
;; Create a new conference voting session
(contract-call? .ConferenceVote create-conference 
  "DevCon 2024" 
  u1000  ;; voting start block
  u2000  ;; voting end block
)
```

### Submitting a Speaker Proposal

```clarity
;; Submit a speaker proposal
(contract-call? .ConferenceVote submit-proposal
  u1                    ;; conference-id
  "John Doe - Web3 Expert"  ;; title
  "Experienced blockchain developer with 5+ years in DeFi"  ;; description
  "speaker"            ;; proposal type
)
```

### Submitting a Topic Proposal

```clarity
;; Submit a topic proposal
(contract-call? .ConferenceVote submit-proposal
  u1                    ;; conference-id
  "The Future of DeFi"  ;; title
  "Exploring emerging trends and technologies in decentralized finance"  ;; description
  "topic"              ;; proposal type
)
```

### Voting for a Proposal

```clarity
;; Vote for a specific proposal
(contract-call? .ConferenceVote vote
  u1  ;; conference-id
  u1  ;; proposal-id
)
```

## Contract Functions Documentation

### Public Functions

#### `create-conference`
Creates a new conference voting session.
- **Parameters**: 
  - `name`: Conference name (max 100 characters)
  - `voting-start`: Block height when voting begins
  - `voting-end`: Block height when voting ends
- **Returns**: Conference ID
- **Restrictions**: Voting end must be after voting start

#### `submit-proposal`
Submits a new proposal (speaker or topic) to a conference.
- **Parameters**:
  - `conference-id`: ID of the target conference
  - `title`: Proposal title (max 200 characters)
  - `description`: Detailed description (max 500 characters)
  - `proposal-type`: Either "speaker" or "topic"
- **Returns**: Proposal ID
- **Restrictions**: Conference must be active, voting must not have ended

#### `vote`
Casts a vote for a specific proposal.
- **Parameters**:
  - `conference-id`: ID of the conference
  - `proposal-id`: ID of the proposal to vote for
- **Returns**: Success boolean
- **Restrictions**: Voting must be active, user cannot vote twice on same proposal

#### `close-conference-voting`
Closes voting for a conference (organizer only).
- **Parameters**: `conference-id`: Conference to close
- **Returns**: Success boolean
- **Restrictions**: Only conference organizer can close voting

#### `transfer-ownership`
Transfers contract ownership to a new principal.
- **Parameters**: `new-owner`: New contract owner principal
- **Returns**: Success boolean
- **Restrictions**: Only current owner can transfer ownership

### Read-Only Functions

#### `get-conference`
Retrieves conference details by ID.
- **Parameters**: `conference-id`: Conference ID
- **Returns**: Conference data or none

#### `get-proposal`
Retrieves proposal details by ID.
- **Parameters**: `proposal-id`: Proposal ID
- **Returns**: Proposal data or none

#### `has-voted`
Checks if a user has voted on a specific proposal.
- **Parameters**: 
  - `conference-id`: Conference ID
  - `proposal-id`: Proposal ID
  - `voter`: Voter principal
- **Returns**: Boolean

#### `get-user-vote-count`
Gets total votes cast by a user in a conference.
- **Parameters**:
  - `conference-id`: Conference ID
  - `voter`: Voter principal
- **Returns**: Vote count

#### `is-voting-active`
Checks if voting is currently active for a conference.
- **Parameters**: `conference-id`: Conference ID
- **Returns**: Boolean

#### `get-conference-counter` / `get-proposal-counter`
Returns current conference or proposal counter values.
- **Returns**: Counter value

#### `get-contract-owner`
Returns the current contract owner.
- **Returns**: Owner principal

## Data Structures

### Conference
```clarity
{
  name: (string-ascii 100),
  organizer: principal,
  voting-start: uint,
  voting-end: uint,
  is-active: bool
}
```

### Proposal
```clarity
{
  conference-id: uint,
  title: (string-ascii 200),
  description: (string-ascii 500),
  proposer: principal,
  proposal-type: (string-ascii 10), ;; "speaker" or "topic"
  vote-count: uint
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-AUTHORIZED | Unauthorized operation |
| 101 | ERR-CONFERENCE-NOT-FOUND | Conference does not exist |
| 102 | ERR-PROPOSAL-NOT-FOUND | Proposal does not exist |
| 103 | ERR-VOTING-CLOSED | Voting period has ended |
| 104 | ERR-ALREADY-VOTED | User has already voted on this proposal |
| 105 | ERR-INVALID-PROPOSAL-TYPE | Proposal type must be "speaker" or "topic" |
| 106 | ERR-VOTING-NOT-STARTED | Voting period has not begun |
| 107 | ERR-CONFERENCE-EXISTS | Conference with this ID already exists |

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contract ConferenceVote ./contracts/ConferenceVote.clar
```

### Testnet Deployment

1. Configure Clarinet.toml for testnet
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Update configuration for mainnet
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Testing

Run the test suite:

```bash
npm test
```

Run with coverage:

```bash
npm run test:coverage
```

## Security Notes

### Implemented Safeguards

- **Double Voting Prevention**: Each user can only vote once per proposal
- **Time-Based Controls**: Voting is restricted to defined time periods
- **Authorization Checks**: Only organizers can close their conferences
- **Input Validation**: All inputs are validated for type and length
- **State Consistency**: All state changes are atomic and validated

### Security Considerations

- **Block Height Dependency**: Voting periods are based on block heights, which can vary in timing
- **Proposal Finality**: Proposals cannot be modified after submission
- **Gas Costs**: Large conferences with many proposals may require significant transaction fees
- **Front-Running**: Vote transactions are public and could be front-run

### Best Practices

- Set appropriate voting periods with sufficient time buffers
- Monitor voting activity during active periods
- Consider implementing proposal submission deadlines
- Test thoroughly on testnet before mainnet deployment
- Keep private keys secure and consider multi-sig for contract ownership

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

[Add your license information here]

## Support

For questions and support:
- Create an issue on GitHub
- Review the Clarity documentation
- Check the Stacks community forums