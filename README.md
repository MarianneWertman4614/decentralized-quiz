# Decentralized Quiz

Smart contract suite for quiz with a focus on user privacy, verifiability, and low-friction UX.

## Overview

Decentralized Quiz is a blockchain-based quiz and governance platform built on the Stacks blockchain. It enables transparent decision-making through on-chain voting, proposal management, and decentralized governance mechanisms while maintaining user privacy and ease of use.

## Features

- **Privacy-Focused**: User participation with optional privacy protections
- **Verifiable Results**: All votes and outcomes recorded on-chain for transparency
- **Low-Friction UX**: Simplified interaction patterns for easy participation
- **Proposal Lifecycle Management**: Complete workflow from creation to execution
- **Flexible Voting**: Multiple voting mechanisms and quorum configurations
- **Governance Token Integration**: Token-weighted voting capabilities

## Architecture

The system provides a comprehensive governance framework:
- Smart contracts for proposal creation and management
- Voting mechanism with configurable parameters
- Proposal execution system
- Transparent result tallying
- Governance token integration for weighted voting

## Smart Contracts

### quiz-governor
Governance logic and proposal lifecycle contract. This contract handles:
- Proposal creation with customizable parameters
- Voting period management
- Vote tallying and result calculation
- Quorum and threshold validation
- Proposal execution logic
- Governance parameter configuration

## Use Cases

- **DAO Governance**: Decentralized decision-making for communities
- **Community Polls**: Gather community sentiment on important topics
- **Protocol Upgrades**: Vote on technical improvements and changes
- **Treasury Management**: Community-controlled fund allocation
- **Parameter Adjustments**: Democratic updates to system configurations
- **Feature Prioritization**: Community-driven product roadmaps

## Technology Stack

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Governance Pattern**: Token-weighted voting with configurable parameters

## Getting Started

### Prerequisites

- Clarinet installed
- Node.js and npm
- Git

### Installation

```bash
git clone <repository-url>
cd decentralized-quiz
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Deploy locally
clarinet integrate
```

## Governance Process

1. **Proposal Creation**: Token holders create proposals with descriptions and parameters
2. **Voting Period**: Community members cast votes during the active period
3. **Vote Tallying**: Automatic calculation of results based on token weight
4. **Quorum Check**: Validation that minimum participation was achieved
5. **Execution**: Approved proposals are executed on-chain

## Configuration

The governance system supports customizable parameters:
- Voting duration
- Quorum requirements
- Approval thresholds
- Minimum proposal stake
- Execution delay periods

## Security

Security features include:
- Time-locked proposal execution
- Double-voting prevention
- Proposal validation
- Admin controls for emergency situations
- Vote weight verification

## Testing

Comprehensive test suite covering:

```bash
npm test
```

## Contributing

Contributions are welcome! Please ensure:
- All tests pass
- Governance logic is thoroughly tested
- Documentation is complete
- Security considerations are addressed

## License

MIT

## Contact

For questions or support, please open an issue in the repository.
