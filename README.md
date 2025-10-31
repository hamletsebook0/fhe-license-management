# FHE License Manager

A privacy-preserving license management platform built on Ethereum using Fully Homomorphic Encryption (FHE) powered by Zama's FHEVM technology. This platform enables organizations to validate software licenses on-chain while maintaining complete data confidentiality.

## 🎯 Project Overview

The FHE License Manager demonstrates how Fully Homomorphic Encryption can revolutionize compliance and license management by enabling:

- **Privacy-Preserving Validation**: Validate licenses against policies without revealing sensitive license data
- **Encrypted Computation**: Perform comparisons, date checks, and permission validations entirely on encrypted data
- **Tamper-Proof Compliance**: Immutable on-chain audit trails without exposing confidential information
- **Decentralized Trust**: No central authority can access raw license data

### Key Features

✅ **Encrypted License Submission** - Submit licenses with encrypted type, issuer, scope, expiry, and conditions  
✅ **FHE-Based Validation** - Validate licenses against encrypted policies using homomorphic operations  
✅ **Aggregated Compliance Dashboards** - View statistics without exposing individual license details  
✅ **Expiration Checking** - Automated expiration detection using encrypted timestamp comparisons  
✅ **Access Control** - Fine-grained permissions for viewing and sharing license data  
✅ **Modern Web3 Interface** - Responsive UI with wallet integration and real-time updates

## 🏗️ Architecture

### Smart Contracts

#### FHELicenseManager.sol.reference (Real FHE Reference Implementation)

**Note**: This is a reference implementation demonstrating real FHE concepts. The actual Zama FHE libraries require special network infrastructure and are not included in this demo deployment. The file is saved with `.reference` extension to serve as documentation.

The contract demonstrates production FHE patterns using Zama's `@fhevm/solidity` library:

- **Encrypted Data Types**: Uses `euint32`, `euint64`, `euint8`, `ebool` for all sensitive data
- **Homomorphic Operations**: `TFHE.eq()`, `TFHE.gt()`, `TFHE.and()`, `TFHE.select()` for computations
- **Zero-Knowledge Validation**: Policy compliance checks without data exposure
- **Gateway Integration**: Inherits from `GatewayCaller` for FHE network operations

Key Functions:
```solidity
submitLicense(licenseId, encryptedType, encryptedIssuer, ...)
validateLicense(licenseId, policyId)
checkExpiration(licenseId)
getComplianceDashboard() // Returns encrypted aggregates
```

#### MockLicenseManager.sol (Sepolia Testnet)

A functionally equivalent mock contract for Ethereum Sepolia deployment:

- Mimics FHE behavior using standard Solidity types
- Identical interface for frontend integration
- Enables testing without FHE infrastructure
- Demonstrates the logical flow for educational purposes

### Frontend Stack

- **Next.js 15** - React framework with App Router and Server Components
- **Wagmi 2.x** - React Hooks for Ethereum integration
- **Viem** - Type-safe Ethereum interactions
- **TailwindCSS** - Utility-first styling framework
- **Framer Motion** - Production-ready animations
- **Radix UI** - Accessible component primitives

### Cryptographic Design

The platform implements a multi-layered privacy architecture:

1. **Client-Side Preparation**: License data is prepared for encryption
2. **On-Chain Encryption**: Data converted to encrypted types using `TFHE.asEuint*()` with input proofs
3. **Homomorphic Validation**: 
   - Type matching: `TFHE.eq(license.type, policy.requiredType)`
   - Expiry checking: `TFHE.gt(license.expiry, policy.minimumExpiry)`
   - Scope validation: `TFHE.and(license.scope, policy.requiredScope)`
4. **Encrypted Results**: Validation status stored as `euint8` (0=Pending, 1=Valid, 2=Invalid, 3=Expired)
5. **Selective Disclosure**: License owners can grant access via `TFHE.allow()`

## 🚀 Quick Start

### Prerequisites

- Node.js 18+ and npm/yarn
- MetaMask or compatible Web3 wallet
- Sepolia ETH for deployment (get from [Sepolia Faucet](https://sepoliafaucet.com/))

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd "real 12"

# Install dependencies
npm install

# Configure environment
cp env.example .env
```

### Environment Configuration

Edit `.env` with your values:

```env
# Sepolia Network
SEPOLIA_RPC_URL=https://ethereum-sepolia-rpc.publicnode.com
SEPOLIA_PRIVATE_KEY=your_private_key_here

# Frontend (Public)
NEXT_PUBLIC_SEPOLIA_RPC_URL=https://ethereum-sepolia-rpc.publicnode.com
NEXT_PUBLIC_CHAIN_ID=11155111
NEXT_PUBLIC_LICENSE_MANAGER_ADDRESS=<deployed_contract_address>
```

### Development

```bash
# Run development server
npm run dev

# Compile smart contracts
npm run compile

# Run Solidity tests
npm run test
```

Visit `http://localhost:3000` to see the application.

## 📦 Deployment

### Deploy Mock Contract to Sepolia

```bash
# Ensure .env is configured with SEPOLIA_PRIVATE_KEY
npm run deploy:sepolia
```

This will:
1. Deploy `MockLicenseManager.sol` to Sepolia
2. Create a default policy for testing
3. Output the contract address

Copy the contract address to `.env`:
```env
NEXT_PUBLIC_LICENSE_MANAGER_ADDRESS=<contract_address>
```

### Deploy Frontend

```bash
# Build for production
npm run build

# Start production server
npm start
```

For Vercel/Netlify deployment, ensure environment variables are configured in your hosting platform.

## 🧪 Testing

### Smart Contract Tests

The project includes comprehensive Solidity tests using Foundry:

```bash
# Run all tests
npx hardhat test

# Run specific test file
npx hardhat test test/MockLicenseManager.t.sol
```

Test Coverage:
- ✅ License submission with validation
- ✅ Policy creation and management
- ✅ Type, scope, and expiry validation
- ✅ Complex bitfield permission checks
- ✅ Expiration detection and status updates
- ✅ Access control and authorization
- ✅ Compliance dashboard aggregation
- ✅ Edge cases and error handling

## 📖 Usage Guide

### 1. Connect Your Wallet

Click "Connect Wallet" in the top-right corner and approve the connection.

### 2. Submit a License

Fill in the license form:
- **License Type**: Basic (1), Premium (2), or Enterprise (3)
- **Issuer ID**: Numeric identifier for the license issuer
- **Scope**: Permission bitfield (Read=1, Write=2, Execute=4, Admin=8)
- **Expiry**: Days from now until expiration
- **Conditions**: Optional additional conditions (numeric)

### 3. Validate License

After submission, administrators can validate licenses against policies:

```javascript
// Create a policy (admin only)
await contract.createPolicy(
  policyId,
  requiredType,      // e.g., TYPE_BASIC (1)
  minimumExpiry,     // Unix timestamp
  requiredScope      // e.g., SCOPE_READ (1)
);

// Validate a license
await contract.validateLicense(licenseId, policyId);
```

### 4. Monitor Compliance

The dashboard displays real-time aggregated statistics:
- Total active licenses
- Successfully validated licenses
- Expired licenses

All without revealing individual license details.

## 🔐 Security Considerations

### Production Deployment

**⚠️ Important**: The `FHELicenseManager.sol` contract uses real FHE and should NOT be deployed to public networks without:

1. Proper FHE network infrastructure (Zama's fhEVM network)
2. Gateway configuration for encrypted input/output
3. Key management for TFHE operations
4. Thorough security audit

The mock contract is provided for Sepolia testing only.

### Best Practices

- Never commit private keys to version control
- Use hardware wallets for production deployments
- Rotate API keys and RPC endpoints regularly
- Implement rate limiting on frontend RPC calls
- Validate all user inputs before blockchain submission

## 🎨 Customization

### Modifying License Types

Edit `lib/contract.ts`:

```typescript
export const LICENSE_TYPES = {
  BASIC: 1,
  PREMIUM: 2,
  ENTERPRISE: 3,
  CUSTOM: 4,  // Add new type
} as const;
```

### Adding New Scopes

Scopes use bitfield encoding (powers of 2):

```typescript
export const SCOPES = {
  READ: 1,      // 0001
  WRITE: 2,     // 0010
  EXECUTE: 4,   // 0100
  ADMIN: 8,     // 1000
  DEPLOY: 16,   // 10000  (new)
} as const;
```

### UI Theme Customization

Modify `tailwind.config.ts` to change colors:

```typescript
colors: {
  primary: {
    DEFAULT: "hsl(217.2 91.2% 59.8%)",  // Change to your brand color
    foreground: "hsl(222.2 47.4% 11.2%)",
  },
}
```

## 🛠️ Technology Stack

### Blockchain & Cryptography
- **Solidity 0.8.28** - Smart contract language
- **Hardhat 3.x** - Development environment
- **@fhevm/solidity 0.8.0** - Zama's FHE library
- **tfhe 0.8.0** - FHE mocking for tests
- **Viem 2.x** - Ethereum client library

### Frontend
- **Next.js 15** - React metaframework
- **React 19** - UI library
- **TypeScript 5.8** - Type safety
- **Wagmi 2.x** - React Hooks for Ethereum
- **TanStack Query** - Async state management
- **Framer Motion 12** - Animation library
- **Radix UI** - Headless components
- **TailwindCSS 3.4** - Styling

## 📂 Project Structure

```
├── app/                    # Next.js App Router
│   ├── layout.tsx         # Root layout with providers
│   ├── page.tsx           # Main landing page
│   ├── providers.tsx      # Web3 providers (Wagmi, React Query)
│   └── globals.css        # Global styles and animations
├── components/            # React components
│   ├── ui/               # Reusable UI primitives
│   ├── wallet-connect.tsx # Wallet connection component
│   ├── license-form.tsx   # License submission form
│   ├── compliance-dashboard.tsx # Stats dashboard
│   └── hero-section.tsx   # Landing hero
├── contracts/             # Solidity smart contracts
│   ├── FHELicenseManager.sol.reference # FHE reference (concept demo)
│   ├── MockLicenseManager.sol          # Mock for Sepolia deployment
│   └── MockLicenseManager.t.sol        # Comprehensive Solidity tests (19 tests)
├── lib/                   # Shared utilities
│   ├── wagmi.ts          # Wagmi configuration
│   ├── contract.ts       # Contract ABI & constants
│   └── utils.ts          # Helper functions
├── scripts/              # Deployment scripts
│   └── deploy-mock.mjs   # Sepolia deployment
├── hardhat.config.ts     # Hardhat configuration
├── next.config.mjs       # Next.js configuration
├── tailwind.config.ts    # Tailwind configuration
└── package.json          # Dependencies and scripts
```

## 🤝 Contributing

This is a demonstration project showcasing FHE capabilities. For production use:

1. Conduct thorough security audits
2. Implement comprehensive testing (unit, integration, e2e)
3. Add proper error handling and recovery mechanisms
4. Implement gas optimization strategies
5. Add monitoring and alerting infrastructure

## 🔗 Resources

- [Zama FHEVM Documentation](https://docs.zama.ai/fhevm)
- [Hardhat Documentation](https://hardhat.org/docs)
- [Next.js Documentation](https://nextjs.org/docs)
- [Wagmi Documentation](https://wagmi.sh)
- [Viem Documentation](https://viem.sh)

## 📄 Technical Notes

### FHE Operations Explained

The contract uses these homomorphic operations:

- `TFHE.asEuint32(value)` - Encrypt a uint32 value
- `TFHE.eq(a, b)` - Encrypted equality check → returns ebool
- `TFHE.gt(a, b)` - Encrypted greater-than → returns ebool
- `TFHE.and(a, b)` - Encrypted AND operation (for ebool or euint)
- `TFHE.select(condition, ifTrue, ifFalse)` - Encrypted ternary operator
- `TFHE.allow(value, address)` - Grant decryption permission

### Gas Considerations

FHE operations are significantly more expensive than regular operations:
- Regular comparison: ~3 gas
- FHE comparison: ~100,000+ gas (network dependent)

Optimize by:
- Batching operations when possible
- Minimizing encrypted comparisons
- Using aggregated data for dashboards

### Data Privacy Guarantees

- License details remain encrypted on-chain
- Only authorized addresses can decrypt (via TFHE.allow)
- Validators see only validation results, not raw data
- Dashboard shows aggregates, not individual licenses
- No central authority has universal access

---

**Built with ❤️ using Zama's FHEVM for true privacy-preserving blockchain applications**
