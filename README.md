# AugmentX

A decentralized platform for tracking, investing in, and managing human augmentation technologies on the Stacks blockchain.

## Overview

AugmentX is a smart contract platform that enables the registration, funding, and management of human augmentation and transhumanist technology projects. The platform facilitates transparent investment tracking, creator reputation management, and community-driven funding for emerging augmentation technologies.

## Features

- **Technology Registration**: Register new augmentation technologies with detailed descriptions, categories, and funding targets
- **Investment Tracking**: Transparent tracking of investments in registered technologies
- **Reputation System**: Automatic reputation scoring for creators and investors based on platform activity
- **Category Management**: Organize technologies by category with automated counting
- **Funding Analytics**: Real-time calculation of funding percentages and target achievement
- **Access Control**: Technology creators can manage their project's active status
- **Platform Fee Management**: Configurable platform fees (max 10%) controlled by contract owner

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Platform Fee**: 2% (default, adjustable up to 10%)

### Data Structures

#### Technologies Map
Stores registered augmentation technologies with the following attributes:
- `name`: Technology name (up to 100 characters)
- `category`: Technology category (up to 50 characters)
- `description`: Detailed description (up to 500 characters)
- `creator`: Principal address of the technology creator
- `total-raised`: Total amount raised in investments
- `target-amount`: Funding target amount
- `active`: Boolean status indicating if technology is active
- `created-at`: Block height at creation time

#### Investments Map
Tracks individual user investments per technology:
- `investor`: Principal address of the investor
- `tech-id`: Technology identifier
- `amount`: Total amount invested
- `invested-at`: Block height of last investment

#### Reputation Scores Map
Maintains user reputation metrics:
- `user`: Principal address
- `score`: Accumulated reputation points
- `contributions`: Total number of contributions

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js v16 or higher (for testing)
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AugmentX
```

2. Navigate to the contract directory:
```bash
cd AugmentX_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Register a New Technology

```clarity
(contract-call? .AugmentX register-technology
    "Neural Interface v2"
    "Neural Enhancement"
    "Advanced brain-computer interface for enhanced cognitive processing"
    u1000000
)
```

### Invest in a Technology

```clarity
(contract-call? .AugmentX invest-in-technology
    u1  ;; tech-id
    u50000  ;; investment amount
)
```

### Query Technology Details

```clarity
(contract-call? .AugmentX get-technology u1)
```

### Check Funding Progress

```clarity
(contract-call? .AugmentX get-funding-percentage u1)
```

### View User Reputation

```clarity
(contract-call? .AugmentX get-reputation 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### register-technology
Register a new augmentation technology on the platform.

**Parameters:**
- `name` (string-ascii 100): Technology name
- `category` (string-ascii 50): Category classification
- `description` (string-ascii 500): Detailed description
- `target-amount` (uint): Funding target amount

**Returns:** `(response uint uint)` - Technology ID on success

**Reputation Reward:** +10 points for creator

#### invest-in-technology
Invest in a registered technology.

**Parameters:**
- `tech-id` (uint): Technology identifier
- `amount` (uint): Investment amount

**Returns:** `(response bool uint)` - True on success

**Requirements:**
- Technology must be active
- Amount must be greater than 0

**Reputation Reward:** +5 points for investor

#### toggle-technology-status
Toggle the active status of a technology (creator only).

**Parameters:**
- `tech-id` (uint): Technology identifier

**Returns:** `(response bool uint)` - True on success

**Authorization:** Only the technology creator can call this function

#### update-platform-fee
Update the platform fee percentage (owner only).

**Parameters:**
- `new-fee` (uint): New fee percentage (max 10)

**Returns:** `(response bool uint)` - True on success

**Authorization:** Only the contract owner can call this function

### Read-Only Functions

#### get-technology
Retrieve details of a specific technology.

**Parameters:**
- `tech-id` (uint): Technology identifier

**Returns:** `(optional {...})` - Technology details or none

#### get-investment
Get investment details for a specific investor and technology.

**Parameters:**
- `investor` (principal): Investor address
- `tech-id` (uint): Technology identifier

**Returns:** `(optional {...})` - Investment details or none

#### get-reputation
Retrieve reputation score for a user.

**Parameters:**
- `user` (principal): User address

**Returns:** `{score: uint, contributions: uint}` - Reputation data

#### get-total-technologies
Get the total number of registered technologies.

**Returns:** `(response uint uint)` - Total count

#### get-total-investments
Get the total number of investments made.

**Returns:** `(response uint uint)` - Total count

#### get-platform-fee
Get the current platform fee percentage.

**Returns:** `(response uint uint)` - Fee percentage

#### get-category-count
Get the number of technologies in a specific category.

**Parameters:**
- `category` (string-ascii 50): Category name

**Returns:** `{count: uint}` - Category count

#### has-reached-target
Check if a technology has reached its funding target.

**Parameters:**
- `tech-id` (uint): Technology identifier

**Returns:** `(response bool uint)` - True if target reached

#### get-funding-percentage
Calculate the funding percentage for a technology.

**Parameters:**
- `tech-id` (uint): Technology identifier

**Returns:** `(response uint uint)` - Percentage (0-100+)

## Deployment Guide

### Local Development (Clarinet Console)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract (automatically deployed in console mode)

3. Test contract interactions using the console

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure mainnet settings in `Clarinet.toml`

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

**Important:** Ensure you have sufficient STX tokens for deployment fees.

## Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Technology not found
- `u102`: Technology already exists
- `u103`: Unauthorized operation
- `u104`: Invalid amount (zero or exceeds limit)
- `u105`: Insufficient balance
- `u106`: Technology is not active

## Security Notes

### Access Controls
- Contract owner has exclusive rights to update platform fees
- Technology creators can only toggle status of their own technologies
- Investment functions are open but require active technology status

### Validation
- All amounts are validated to be greater than zero
- Platform fee is capped at 10% maximum
- Technology active status is checked before accepting investments

### Reputation System
- Reputation points are automatically awarded:
  - Technology registration: +10 points
  - Investment: +5 points
- Reputation is non-transferable and tied to principal addresses

### Best Practices
- Always verify technology details before investing
- Check funding percentage and target achievement
- Monitor technology active status
- Review creator reputation scores
- Understand that investments are tracked but not automatically refundable

### Audit Recommendations
- Conduct thorough security audits before mainnet deployment
- Test all edge cases in testnet environment
- Implement comprehensive integration tests
- Consider adding withdrawal mechanisms for investors
- Evaluate adding time-lock features for fundraising periods

## Testing

The project includes a comprehensive test suite using Vitest and Clarinet SDK.

### Run Tests

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

### Test Structure

Tests should cover:
- Technology registration and validation
- Investment tracking and accumulation
- Reputation system calculations
- Access control enforcement
- Edge cases and error conditions
- Funding percentage calculations

## Contributing

Contributions are welcome. Please ensure:
- All tests pass before submitting pull requests
- New features include corresponding tests
- Code follows Clarity best practices
- Documentation is updated accordingly

## License

ISC

## Contact

For questions, issues, or contributions, please open an issue in the project repository.

## Roadmap

Future enhancements may include:
- Investor withdrawal mechanisms
- Time-locked fundraising periods
- Multi-token support
- Governance voting for platform decisions
- Enhanced reputation algorithms
- Technology milestone tracking
- Automated fund distribution upon target achievement

---

**Disclaimer:** This smart contract handles financial transactions. Users should conduct their own research and understand the risks involved in blockchain-based investments. The platform does not guarantee returns or technology success.
