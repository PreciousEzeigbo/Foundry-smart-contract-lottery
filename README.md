# Smart Contract Lottery (Raffle) 🎲

A decentralized lottery/raffle system built with Solidity and Foundry, utilizing Chainlink VRF v2.5 for provably fair random winner selection and Chainlink Automation for automated lottery draws.

## 📋 Table of Contents

- [About](#about)
- [Features](#features)
- [Getting Started](#getting-started)
- [Usage](#usage)
- [Contract Architecture](#contract-architecture)
- [Testing](#testing)
- [Deployment](#deployment)
- [Security](#security)
- [Contributing](#contributing)
- [License](#license)

## 🎯 About

This project implements a smart contract-based lottery system where:

- Users can enter by paying an entrance fee
- A winner is selected randomly using Chainlink VRF (Verifiable Random Function)
- The lottery automatically resets after each draw using Chainlink Automation
- All funds are automatically transferred to the winner

**Author:** Precious Ezeigbo  
**Solidity Version:** ^0.8.19

## ✨ Features

- **🔒 Provably Fair**: Uses Chainlink VRF v2.5 for cryptographically secure random number generation
- **⚡ Automated**: Chainlink Automation ensures lottery draws happen automatically
- **🌐 Multi-Network**: Supports local development (Anvil) and Ethereum Sepolia testnet
- **🧪 Comprehensive Testing**: Includes unit tests and integration tests
- **📊 Gas Optimized**: Optimized for minimal gas consumption
- **🛡️ Security Focused**: Implements checks-effects-interactions pattern and reentrancy guards

## 🚀 Getting Started

### Prerequisites

- [Git](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git)
- [Foundry](https://getfoundry.sh/)
- [Node.js](https://nodejs.org/) (optional, for additional tooling)

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/your-username/foundry-smart-contract-lottery
   cd foundry-smart-contract-lottery
   ```

2. **Install dependencies**

   ```bash
   make install
   ```

   Or manually:

   ```bash
   forge install Cyfrin/foundry-devops --no-git
   forge install transmissions11/solmate@v6 --no-git
   forge install smartcontractkit/chainlink-brownie-contracts --no-git
   forge install foundry-rs/forge-std --no-git
   ```

3. **Build the project**
   ```bash
   make build
   # or
   forge build
   ```

### Environment Setup

1. **Create a `.env` file** (copy from `.env.example`)

   ```bash
   cp .env.example .env
   ```

2. **Add your environment variables**

   ```env
   SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
   ETHERSCAN_API_KEY=your_etherscan_api_key
   ```

3. **Set up your wallet** (for deployments)
   ```bash
   cast wallet import myaccount --interactive
   ```

## 📖 Usage

### Quick Start with Make

```bash
# Install dependencies
make install

# Build contracts
make build

# Run tests
make test

# Deploy locally
make deploy

# Get help
make help
```

### Manual Commands

#### Build

```bash
forge build
```

#### Test

```bash
# Run all tests
forge test

# Run tests with verbosity
forge test -vv

# Run specific test
forge test --match-test testFunctionName

# Run tests on forked network
forge test --fork-url $SEPOLIA_RPC_URL
```

#### Deploy

**Local Deployment (Anvil):**

```bash
# Start local blockchain
anvil

# Deploy to local network
forge script script/DeployRaffle.s.sol --rpc-url http://127.0.0.1:8545 --broadcast
```

**Testnet Deployment (Sepolia):**

```bash
forge script script/DeployRaffle.s.sol --rpc-url $SEPOLIA_RPC_URL --account myaccount --broadcast --verify
```

#### Interact with Contract

**Fund Subscription:**

```bash
forge script script/Interactions.s.sol:FundSubscription --rpc-url $SEPOLIA_RPC_URL --account myaccount --sender $(cast wallet address --account myaccount) --broadcast
```

**Add Consumer:**

```bash
forge script script/Interactions.s.sol:AddConsumer --rpc-url $SEPOLIA_RPC_URL --account myaccount --broadcast
```

## 🏗️ Contract Architecture

### Core Contracts

#### `Raffle.sol`

The main lottery contract that:

- Accepts entries with entrance fee validation
- Manages raffle state (OPEN/CALCULATING)
- Integrates with Chainlink VRF for random winner selection
- Handles automatic prize distribution

#### `HelperConfig.s.sol`

Configuration contract that:

- Manages network-specific parameters
- Deploys mocks for local testing
- Provides configuration for different environments

#### `DeployRaffle.s.sol`

Deployment script that:

- Deploys the Raffle contract
- Sets up Chainlink VRF subscription
- Configures contract parameters

### Key Features

**State Management:**

- `OPEN`: Players can enter the raffle
- `CALCULATING`: Random number being generated, entries closed

**Events:**

- `RaffleEntered`: Emitted when a player enters
- `WinnerPicked`: Emitted when a winner is selected
- `RequestedRaffleWinner`: Emitted when random number requested

**Functions:**

- `enterRaffle()`: Enter the lottery with entrance fee
- `checkUpKeep()`: Check if upkeep is needed (Automation compatible)
- `performUpKeep()`: Trigger winner selection process
- `fulfillRandomWords()`: Callback from Chainlink VRF

## 🧪 Testing

The project includes comprehensive test suites:

### Unit Tests

Located in `test/unit/RaffleTest.t.sol`

- Tests individual contract functions
- Validates state changes
- Checks error conditions
- Verifies event emissions

### Integration Tests

Located in `test/integration/Interactions.t.sol`

- Tests end-to-end workflows
- Validates cross-contract interactions
- Tests deployment scripts

### Run Tests

```bash
# All tests
forge test

# Unit tests only
forge test --match-path "**/unit/**"

# Integration tests only
forge test --match-path "**/integration/**"

# With gas reporting
forge test --gas-report

# Generate coverage report
forge coverage
```

## 🚀 Deployment

### Supported Networks

- **Local (Anvil)**: For development and testing
- **Ethereum Sepolia**: For testnet deployment

### Deployment Process

1. **Prepare Environment**

   ```bash
   # Set up RPC URL
   export SEPOLIA_RPC_URL="your_rpc_url"

   # Import your wallet
   cast wallet import deployer --interactive
   ```

2. **Deploy Contract**

   ```bash
   forge script script/DeployRaffle.s.sol \
     --rpc-url $SEPOLIA_RPC_URL \
     --account deployer \
     --broadcast \
     --verify
   ```

3. **Fund VRF Subscription**
   ```bash
   forge script script/Interactions.s.sol:FundSubscription \
     --rpc-url $SEPOLIA_RPC_URL \
     --account deployer \
     --broadcast
   ```

### Contract Addresses

Update after deployment:

- **Sepolia Testnet**: `0x...` (Update with actual address)
- **Local**: Deployed fresh each time

## 🔐 Security

### Security Measures

- **Reentrancy Protection**: Uses Chainlink's base contracts with built-in protection
- **Access Control**: Owner-only functions for critical operations
- **Input Validation**: Comprehensive checks on all user inputs
- **State Management**: Proper state transitions prevent exploitation
- **Randomness**: Chainlink VRF ensures unpredictable and verifiable randomness

### Audit Considerations

- Follow checks-effects-interactions pattern
- Use established libraries (OpenZeppelin, Chainlink)
- Comprehensive test coverage
- Gas optimization without compromising security

## 🛠️ Development

### Project Structure

```
├── src/
│   └── Raffle.sol              # Main lottery contract
├── script/
│   ├── DeployRaffle.s.sol      # Deployment script
│   ├── HelperConfig.s.sol      # Network configuration
│   └── Interactions.s.sol      # Interaction scripts
├── test/
│   ├── unit/                   # Unit tests
│   │   └── RaffleTest.t.sol
│   └── integration/            # Integration tests
│       └── Interactions.t.sol
├── lib/                        # Dependencies
├── foundry.toml               # Foundry configuration
└── Makefile                   # Build automation
```

### Dependencies

- **Chainlink Contracts v1.3.0**: VRF and Automation
- **Forge Std v1.10.0**: Testing utilities
- **Foundry DevOps**: Deployment tools
- **Solmate v6.0.0**: Gas-optimized utilities

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines

- Write comprehensive tests for new features
- Follow Solidity style guidelines
- Add appropriate documentation
- Ensure all tests pass before submitting

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Links

- [Foundry Documentation](https://book.getfoundry.sh/)
- [Chainlink VRF Documentation](https://docs.chain.link/vrf)
- [Chainlink Automation Documentation](https://docs.chain.link/automation)

## ⚠️ Disclaimer

This project is for educational purposes. Use at your own risk in production environments. Always conduct thorough security audits before deploying to mainnet.
