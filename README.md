# 🌉 Cross-Chain Token Bridge

A decentralized token bridge built on Stacks blockchain that enables seamless asset transfer between different blockchain networks. 

## 🚀 Features

- 🔒 **Secure Token Locking**: Lock tokens on source chain for cross-chain transfers
- 🔓 **Validator-Based Unlocking**: Multi-validator system for secure token releases
- 💰 **Bridge Fees**: Configurable fees for bridge operations
- ⚡ **Multi-Chain Support**: Support for multiple blockchain networks
- 🛡️ **Emergency Controls**: Owner-controlled emergency functions
- 📊 **Transaction Tracking**: Complete audit trail of bridge operations
- 🎯 **SIP-010 Compliant**: Full fungible token standard compliance
- 📈 **Real-Time Analytics**: Bridge performance metrics and statistics
- 🔍 **Validator Performance**: Track validator activity and efficiency
- 📅 **Daily Statistics**: Granular daily tracking per chain
- 🔐 **Multi-Signature Security**: Configurable validator threshold for transaction approval
- ✅ **Consensus-Based Validation**: Require multiple validators to approve withdrawals
- 🛡️ **Byzantine Fault Tolerance**: Protect against single validator compromise

## 🏗️ Architecture

The bridge operates using a lock-and-mint mechanism:
1. **Lock Phase**: Tokens are locked on the source chain
2. **Validation Phase**: Validators confirm the lock transaction
3. **Mint Phase**: Equivalent tokens are minted on the destination chain
4. **Claim Phase**: Users claim their tokens on the destination chain

## 📋 Contract Functions

### 🔍 Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-name` | Returns token name |
| `get-symbol` | Returns token symbol |
| `get-decimals` | Returns token decimals |
| `get-balance` | Returns balance of an address |
| `get-total-supply` | Returns total token supply |
| `get-bridge-fee` | Returns current bridge fee |
| `get-bridge-limits` | Returns min/max bridge amounts |
| `is-bridge-paused` | Returns bridge pause status |
| `is-chain-supported` | Checks if chain is supported |
| `get-bridge-transaction` | Returns bridge transaction details |
| `get-pending-withdrawal` | Returns pending withdrawal info |
| `is-validator` | Checks if address is a validator |
| `get-bridge-analytics` | Returns overall bridge statistics |
| `get-chain-statistics` | Returns statistics for specific chain |
| `get-daily-statistics` | Returns daily stats for chain |
| `get-validator-performance` | Returns validator activity metrics |
| `get-current-day` | Returns current day number |
| `calculate-bridge-efficiency` | Returns fee-to-volume ratio |
| `get-validation-threshold` | Returns required signature count |
| `get-active-validator-count` | Returns total active validators |
| `get-transaction-signatures` | Returns signatures for transaction |
| `has-validator-signed` | Checks if validator signed transaction |
| `is-transaction-approved` | Checks if threshold met |

### 📝 Public Functions

#### 💸 Token Operations
- `transfer` - Transfer tokens between addresses
- `mint` - Mint new tokens (owner only)
- `burn` - Burn tokens from sender

#### 🌉 Bridge Operations
- `bridge-lock` - Lock tokens for cross-chain transfer
- `bridge-unlock` - Validate cross-chain transaction (validators only)
- `claim-bridge-tokens` - Claim validated tokens

#### ⚙️ Admin Functions
- `set-bridge-paused` - Pause/unpause bridge operations
- `add-supported-chain` - Add support for new blockchain
- `remove-supported-chain` - Remove blockchain support
- `add-validator` - Add bridge validator
- `remove-validator` - Remove bridge validator
- `update-bridge-fee` - Update bridge fee
- `update-bridge-limits` - Update bridge amount limits
- `set-validation-threshold` - Set multi-sig threshold
- `emergency-withdraw` - Emergency token withdrawal

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm/yarn

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd Cross-Chain-Token-Bridge
```

2. **Install dependencies**
```bash
npm install
```

3. **Deploy the contract**
```bash
clarinet deployments apply -e testnet
```

### 🔧 Configuration

The contract initializes with:
- 🪙 **Token Name**: "CrossBridge Token"
- 🏷️ **Symbol**: "CBT"
- 🔢 **Decimals**: 6
- 💰 **Bridge Fee**: 1,000 units
- 📊 **Min Bridge Amount**: 100,000 units
- 📈 **Max Bridge Amount**: 100,000,000,000 units
- 🌐 **Supported Chains**: Ethereum (1), BSC (56), Polygon (137)

## 📖 Usage Examples

### 🔒 Locking Tokens for Bridge Transfer

```clarity
;; Lock 1,000,000 tokens for transfer to Ethereum
(contract-call? .cross-chain-token-bridge bridge-lock 
  u1000000 
  0x742d35cc6001c30e4b7a3dad9a7bb9c2e4e7c5f8
  u1)
```

### 🔓 Validator Unlocking Tokens

```clarity
;; Validator confirms cross-chain transaction
(contract-call? .cross-chain-token-bridge bridge-unlock
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1000000)
```

### 🎯 Claiming Bridged Tokens

```clarity
;; Claim tokens after validator approval
(contract-call? .cross-chain-token-bridge claim-bridge-tokens
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

### 🔧 Admin Operations

```clarity
;; Add new supported chain
(contract-call? .cross-chain-token-bridge add-supported-chain u43114)

;; Add validator
(contract-call? .cross-chain-token-bridge add-validator 'ST1VALIDATOR123...)

;; Update bridge fee
(contract-call? .cross-chain-token-bridge update-bridge-fee u2000)
```

### 📈 Analytics & Monitoring

```clarity
;; Get overall bridge statistics
(contract-call? .cross-chain-token-bridge get-bridge-analytics)
;; Returns: {total-volume: uint, total-transactions: uint, total-fees: uint, launch-block: uint, uptime-blocks: uint}

;; Get chain-specific statistics
(contract-call? .cross-chain-token-bridge get-chain-statistics u1)
;; Returns: {total-volume: uint, transaction-count: uint, total-fees-collected: uint, last-activity: uint}

;; Get daily statistics for Ethereum
(contract-call? .cross-chain-token-bridge get-daily-statistics u1 u365)
;; Returns: {volume: uint, transactions: uint, fees: uint}

;; Check validator performance
(contract-call? .cross-chain-token-bridge get-validator-performance 'ST1VALIDATOR123...)
;; Returns: {validations-count: uint, first-validation: uint, last-validation: uint}

;; Calculate bridge efficiency (fee ratio)
(contract-call? .cross-chain-token-bridge calculate-bridge-efficiency)
;; Returns: fee-to-volume ratio in basis points
```

### 🔐 Multi-Signature Validation

```clarity
;; Set validation threshold (requires 3 of 5 validators)
(contract-call? .cross-chain-token-bridge set-validation-threshold u3)

;; Check transaction approval status
(contract-call? .cross-chain-token-bridge is-transaction-approved 0x1234...)
;; Returns: true if threshold met

;; Get transaction signatures
(contract-call? .cross-chain-token-bridge get-transaction-signatures 0x1234...)
;; Returns: {signature-count: uint, validators: (list principal)}

;; Check if specific validator signed
(contract-call? .cross-chain-token-bridge has-validator-signed 0x1234... 'ST1VALIDATOR...)
;; Returns: true/false

;; Get current threshold and validator count
(contract-call? .cross-chain-token-bridge get-validation-threshold)
;; Returns: u2 (default)
(contract-call? .cross-chain-token-bridge get-active-validator-count)
;; Returns: total active validators
```

## 🧪 Testing

Run the test suite:

```bash
clarinet test
```

Run specific test file:
```bash
clarinet test tests/cross-chain-token-bridge_test.ts
```

## 🔐 Security Features

- ✅ **Owner-only admin functions**
- ✅ **Validator-based cross-chain verification**
- ✅ **Duplicate transaction prevention**
- ✅ **Amount limits and validation**
- ✅ **Emergency pause mechanism**
- ✅ **Transaction expiry checks**

## 🌐 Supported Chains

| Chain | Chain ID | Status |
|-------|----------|--------|
| Ethereum | 1 | ✅ Active |
| BSC | 56 | ✅ Active |
| Polygon | 137 | ✅ Active |

## 📊 Bridge Limits

- **Minimum Bridge Amount**: 100,000 units (0.1 CBT)
- **Maximum Bridge Amount**: 100,000,000,000 units (100,000 CBT)
- **Bridge Fee**: 1,000 units (0.001 CBT)

## 🛠️ Development

### Project Structure
```
├── contracts/
│   └── cross-chain-token-bridge.clar
├── tests/
│   └── cross-chain-token-bridge_test.ts
├── settings/
│   └── Testnet.toml
├── Clarinet.toml
└── README.md
```

### Adding New Chains

1. Call `add-supported-chain` with the new chain ID
2. Update your off-chain infrastructure to support the new chain
3. Add validators for the new chain

### Validator Management

Validators are responsible for confirming cross-chain transactions. To become a validator:

1. Contact the contract owner
2. Provide your Stacks address
3. Wait for approval via `add-validator` function

## 🚨 Error Codes

| Code | Description |
|------|-------------|
| u100 | Owner only operation |
| u101 | Insufficient balance |
| u102 | Invalid amount |
| u103 | Bridge is paused |
| u104 | Invalid/unsupported chain |
| u105 | Duplicate transaction |
| u106 | Invalid signature |
| u107 | Transaction expired |
| u108 | Invalid recipient |
| u109 | Insufficient signatures |
| u110 | Validator already signed |
| u111 | Invalid threshold |

## 📄 License

This project is licensed under the MIT License.

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)
- [Clarity Reference](https://docs.stacks.co/clarity/)

## ⚠️ Disclaimer

This is an MVP implementation for educational purposes. Please conduct thorough security audits before using in production environments.
