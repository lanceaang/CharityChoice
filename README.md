# CharityChoice

**CharityChoice** is a decentralized voting system smart contract built on the Stacks blockchain that enables transparent and democratic allocation of charitable donations. Users can vote for their preferred charities from a curated list, providing a trustless mechanism for community-driven charitable giving decisions.

## Features

- **Democratic Charity Selection**: Community members can vote for their preferred charities
- **Owner-Managed Charity List**: Contract owner can add and manage charitable organizations  
- **One Vote Per User**: Each address can vote only once, ensuring fair representation
- **Transparent Vote Tracking**: All votes and charity information are publicly accessible
- **Voting Control**: Contract owner can open/close voting periods as needed
- **Charity Management**: Owner can deactivate charities while preserving vote history
- **Real-time Results**: Live vote counts and voting statistics
- **Name-based Lookup**: Find charities by name in addition to ID-based queries

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Testing Framework**: Vitest with Clarinet SDK

### Data Structures

- **Charities Map**: Stores charity information (name, description, vote count, active status)
- **User Votes Map**: Tracks which charity each user voted for
- **Name-to-ID Map**: Enables charity lookup by name
- **Global Counters**: Tracks total charities, total votes, and voting status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd CharityChoice
   ```

2. **Navigate to contract directory**:
   ```bash
   cd CharityChoice_contract
   ```

3. **Install dependencies**:
   ```bash
   npm install
   ```

4. **Check contract syntax**:
   ```bash
   clarinet check
   ```

5. **Run tests**:
   ```bash
   npm test
   ```

## Usage Examples

### Adding a Charity (Owner Only)

```clarity
;; Add a new charity to the voting list
(contract-call? .CharityChoice add-charity "Red Cross" "International humanitarian organization providing emergency assistance")
```

### Voting for a Charity

```clarity
;; Vote for charity with ID 1
(contract-call? .CharityChoice vote-for-charity u1)
```

### Checking Voting Status

```clarity
;; Check if voting is currently open
(contract-call? .CharityChoice is-voting-open)

;; Get voting summary
(contract-call? .CharityChoice get-voting-summary)
```

### Querying Charity Information

```clarity
;; Get charity by ID
(contract-call? .CharityChoice get-charity u1)

;; Find charity ID by name
(contract-call? .CharityChoice get-charity-id-by-name "Red Cross")

;; Check if user has voted
(contract-call? .CharityChoice has-user-voted 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### `add-charity (name description)`
**Access**: Owner only  
**Purpose**: Add a new charity to the voting list  
**Parameters**:
- `name`: (string-ascii 50) - Charity name
- `description`: (string-ascii 200) - Charity description  
**Returns**: `(response uint uint)` - New charity ID on success

#### `vote-for-charity (charity-id)`
**Access**: Public  
**Purpose**: Cast a vote for a specific charity  
**Parameters**:
- `charity-id`: uint - ID of the charity to vote for  
**Returns**: `(response bool uint)` - Success status

#### `toggle-voting ()`
**Access**: Owner only  
**Purpose**: Open or close the voting period  
**Returns**: `(response bool uint)` - New voting status

#### `deactivate-charity (charity-id)`
**Access**: Owner only  
**Purpose**: Deactivate a charity (prevents new votes)  
**Parameters**:
- `charity-id`: uint - ID of charity to deactivate  
**Returns**: `(response bool uint)` - Success status

### Read-Only Functions

#### `get-charity (charity-id)`
Returns complete charity information including vote count

#### `get-charity-id-by-name (name)`
Find charity ID using charity name

#### `has-user-voted (voter)`
Check if a specific user has already voted

#### `get-user-vote (voter)`
Get details of a user's vote

#### `is-voting-open ()`
Check current voting status

#### `get-charity-count ()`
Get total number of registered charities

#### `get-total-votes ()`
Get total number of votes cast

#### `get-contract-owner ()`
Get the contract owner's principal

#### `get-voting-summary ()`
Get comprehensive voting statistics

### Error Codes

- `u100`: ERR-OWNER-ONLY - Function restricted to contract owner
- `u101`: ERR-NOT-FOUND - Requested charity not found
- `u102`: ERR-ALREADY-VOTED - User has already cast a vote
- `u103`: ERR-VOTING-CLOSED - Voting period is currently closed
- `u104`: ERR-INVALID-CHARITY - Charity is inactive or invalid
- `u105`: ERR-ALREADY-EXISTS - Charity name already registered

## Deployment Guide

### Local Development

1. **Start Clarinet console**:
   ```bash
   clarinet console
   ```

2. **Deploy locally**:
   ```clarity
   ::deploy_contracts
   ```

3. **Test functions**:
   ```clarity
   (contract-call? .CharityChoice add-charity "Test Charity" "Test Description")
   (contract-call? .CharityChoice vote-for-charity u1)
   ```

### Testnet Deployment

1. **Configure network settings**:
   Edit `settings/Testnet.toml` with your testnet configuration

2. **Deploy to testnet**:
   ```bash
   clarinet deployments apply --network=testnet
   ```

### Mainnet Deployment

1. **Configure network settings**:
   Edit `settings/Mainnet.toml` with mainnet configuration

2. **Deploy to mainnet** (use with caution):
   ```bash
   clarinet deployments apply --network=mainnet
   ```

## Security Notes

### Access Control
- **Owner Privileges**: Only the contract deployer can add charities, toggle voting, and deactivate charities
- **Immutable Ownership**: Contract ownership is set at deployment and cannot be transferred
- **Vote Integrity**: Each address can vote only once, preventing multiple voting

### Data Validation
- **Input Limits**: Charity names limited to 50 characters, descriptions to 200 characters
- **Existence Checks**: All functions validate charity existence before operations
- **State Checks**: Voting functions verify that voting is open and charities are active

### Best Practices
- **Test Thoroughly**: Always test on testnet before mainnet deployment
- **Monitor Voting**: Regularly check voting status and results
- **Backup Data**: Ensure you have backups of charity information
- **Gas Optimization**: Functions are designed for efficient gas usage

### Potential Risks
- **Centralization**: Contract owner has significant control over the system
- **Immutability**: Vote records cannot be modified once cast
- **Network Dependency**: Relies on Stacks blockchain availability

## Development

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:report

# Watch mode for development
npm run test:watch
```

### Project Structure

```
CharityChoice_contract/
├── Clarinet.toml          # Clarinet configuration
├── package.json           # Node.js dependencies
├── contracts/
│   └── CharityChoice.clar # Main smart contract
├── tests/
│   └── CharityChoice.test.ts # Contract tests
├── settings/
│   ├── Devnet.toml       # Development network config
│   ├── Testnet.toml      # Testnet configuration
│   └── Mainnet.toml      # Mainnet configuration
├── tsconfig.json         # TypeScript configuration
└── vitest.config.js      # Test configuration
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/new-feature`)
3. Write tests for your changes
4. Ensure all tests pass (`npm test`)
5. Commit your changes (`git commit -am 'Add new feature'`)
6. Push to the branch (`git push origin feature/new-feature`)
7. Create a Pull Request

## License

This project is licensed under the ISC License. See the LICENSE file for details.

## Support

For questions, issues, or contributions, please:
- Open an issue on GitHub
- Join our community discussions
- Review the documentation and test files for examples

---

**Note**: This smart contract handles voting for charitable purposes. Please ensure you understand the implications and test thoroughly before deploying to mainnet.