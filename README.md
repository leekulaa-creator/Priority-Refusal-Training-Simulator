# Priority Refusal Training Simulator

A smart contract system designed to build muscle memory for saying no without drama. This project helps users develop healthy boundary-setting skills through automated detection and template-based response generation.

## Overview

The Priority Refusal Training Simulator is a blockchain-based training system built on the Stacks blockchain using Clarity smart contracts. It provides two core functionalities:

1. **Request Anti-Inertia Filter**: Detects automatic "yes" impulses within the first 10 seconds of receiving a request
2. **Gracious Decline Template Kit**: Generates polite, specific, and boundary-honoring replies for declining requests

## Purpose

Many people struggle with saying "no" to requests, often defaulting to automatic acceptance due to social pressure, fear of conflict, or ingrained patterns. This system helps users:

- Recognize their automatic response patterns
- Create intentional pauses before committing
- Craft respectful and clear boundaries
- Build confidence in declining requests gracefully

## Architecture

### Smart Contracts

#### 1. Request Anti-Inertia Filter (`request-anti-inertia-filter.clar`)

This contract monitors user responses to incoming requests and identifies patterns of automatic acceptance. It tracks:
- Response timing (flags responses within 10 seconds)
- User response history
- Pattern analysis for impulsive acceptances
- Training metrics and progress

#### 2. Gracious Decline Template Kit (`gracious-decline-template-kit.clar`)

This contract provides a library of professionally crafted decline templates that maintain relationships while setting clear boundaries. Features include:
- Multiple template categories (time constraints, priorities, capacity, etc.)
- Customizable response parameters
- Template usage tracking
- Effectiveness metrics

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/leekulaa-creator/Priority-Refusal-Training-Simulator.git

# Navigate to project directory
cd Priority-Refusal-Training-Simulator

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Deploy to devnet
clarinet integrate
```

## Contract Usage

### Request Anti-Inertia Filter

```clarity
;; Record a new request
(contract-call? .request-anti-inertia-filter record-request u1 "Meeting invitation")

;; Record a response
(contract-call? .request-anti-inertia-filter record-response u1 true u5)

;; Check if response was impulsive
(contract-call? .request-anti-inertia-filter check-impulse-flag u1)
```

### Gracious Decline Template Kit

```clarity
;; Get a decline template
(contract-call? .gracious-decline-template-kit get-template u1)

;; Use a template for a decline
(contract-call? .gracious-decline-template-kit use-template u1 u100)

;; Record effectiveness feedback
(contract-call? .gracious-decline-template-kit record-feedback u1 u100 true)
```

## Benefits

- **Personal Growth**: Develop healthier communication patterns
- **Boundary Protection**: Maintain personal time and energy
- **Relationship Preservation**: Decline requests without damaging connections
- **Data-Driven Insights**: Track progress and patterns over time
- **Blockchain Transparency**: Immutable record of training progress

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Contact

For questions or support, please open an issue on GitHub.

---

**Note**: This is a training tool designed to help build better communication habits. It should be used as part of a broader personal development practice.
