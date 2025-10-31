# Quick Start Guide

This guide will help you get the FHE License Management platform running in minutes.

## ✅ Prerequisites Checklist

- [ ] Node.js 18+ installed
- [ ] MetaMask or compatible Web3 wallet
- [ ] Sepolia ETH (from [faucet](https://sepoliafaucet.com/))
- [ ] Code editor (VS Code recommended)

## 🚀 Setup (5 minutes)

### 1. Install Dependencies

```bash
npm install
```

This will install ~1000 packages including:
- Next.js 15 (frontend framework)
- Hardhat 3 (smart contract development)
- Wagmi 2 (React hooks for Ethereum)
- All UI components and dependencies

### 2. Configure Environment

```bash
# Copy the example environment file
cp env.example .env

# Edit .env with your values
```

Required variables:
```env
SEPOLIA_RPC_URL=https://ethereum-sepolia-rpc.publicnode.com
SEPOLIA_PRIVATE_KEY=your_private_key_here_without_0x_prefix
```

⚠️ **Security**: Never commit your `.env` file or share your private key!

### 3. Compile Contracts

```bash
npm run compile
```

Expected output:
```
Compiled 1 Solidity file with solc 0.8.28
```

### 4. Run Tests (Optional)

```bash
npm test
```

You should see all 19 tests passing ✅

## 🌐 Deploy to Sepolia

### Deploy the Mock License Manager

```bash
npm run deploy:sepolia
```

Expected output:
```
MockLicenseManager deployed to: 0x...
Sample policy created with ID: 0x...
```

**Important**: Copy the contract address and add it to your `.env`:

```env
NEXT_PUBLIC_LICENSE_MANAGER_ADDRESS=0x_your_deployed_address_here
```

## 💻 Run Frontend Locally

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) in your browser.

### What You'll See

1. **Hero Section** - Introduction to the platform
2. **Compliance Dashboard** - Shows total active/validated/expired licenses
3. **License Submission Form** - Submit new licenses
4. **How It Works** - Step-by-step guide

## 🔗 Connect Your Wallet

1. Click "Connect Wallet" in the top-right corner
2. Approve the connection in MetaMask
3. Switch to Sepolia network if prompted
4. Your address will appear in the header

## 📝 Submit Your First License

1. Ensure your wallet is connected
2. Fill in the license form:
   - **License Type**: Choose Basic, Premium, or Enterprise
   - **Issuer ID**: Any number (e.g., 12345)
   - **Permissions Scope**: Choose Read, Write, Execute, or combinations
   - **Expiry**: Days from now (e.g., 365)
   - **Conditions**: Optional (default 0)

3. Click "Submit License"
4. Confirm the transaction in MetaMask
5. Wait for confirmation (usually 10-30 seconds on Sepolia)
6. Success! Check the dashboard for updated stats

## 🎯 Next Steps

### Test License Validation

Open your browser console and run:

```javascript
// Get the contract instance (you'll need to write this in a script)
const policyId = "0x" + "DEFAULT_POLICY".padStart(64, "0");
const licenseId = "0x_your_license_id";

// Call validate function
await contract.validateLicense(licenseId, policyId);
```

### Monitor Blockchain Activity

- View your transactions on [Sepolia Etherscan](https://sepolia.etherscan.io/)
- Check contract interactions and events
- Monitor gas usage

### Customize the UI

1. Edit `tailwind.config.ts` to change colors
2. Modify `app/page.tsx` to adjust layout
3. Update `components/` for new features

## 🐛 Troubleshooting

### "Transaction Failed"

- Check you have enough Sepolia ETH
- Verify RPC endpoint is working
- Ensure contract address is set in `.env`

### "Cannot connect to localhost:3000"

```bash
# Kill any process on port 3000
npx kill-port 3000

# Restart dev server
npm run dev
```

### "Module not found" errors

```bash
# Clear cache and reinstall
rm -rf node_modules package-lock.json
npm install
```

### Contract not compiling

```bash
# Clean artifacts
rm -rf artifacts cache

# Recompile
npm run compile
```

## 📊 Project Stats

- **Smart Contracts**: 1 deployable (MockLicenseManager.sol)
- **Test Coverage**: 19 comprehensive tests
- **Frontend Components**: 15+ reusable components
- **Lines of Code**: ~2,500+
- **Dependencies**: ~1,000 packages
- **Build Time**: ~30 seconds
- **Test Run Time**: ~5 seconds

## 🎓 Learning Path

1. **Day 1**: Deploy and interact with the mock contract
2. **Day 2**: Understand the FHE reference implementation
3. **Day 3**: Customize UI and add new features
4. **Day 4**: Explore FHE concepts and Zama documentation
5. **Day 5**: Plan your own FHE application

## 📚 Key Files to Explore

1. `contracts/MockLicenseManager.sol` - Main smart contract
2. `contracts/FHELicenseManager.sol.reference` - FHE implementation reference
3. `contracts/FHE_README.md` - FHE concepts explanation
4. `app/page.tsx` - Main frontend page
5. `components/license-form.tsx` - License submission logic
6. `lib/contract.ts` - Contract ABI and constants

## 🎉 You're Ready!

The platform is now running locally. You can:

- ✅ Submit licenses on Sepolia testnet
- ✅ Validate licenses against policies
- ✅ Monitor compliance dashboards
- ✅ Learn FHE concepts through code

## 💡 Tips

- Use Sepolia testnet ETH liberally (it's free!)
- Keep your private key secure
- Read the main README.md for detailed documentation
- Experiment with different license types and scopes
- Check the browser console for debug information

## 🆘 Need Help?

- Check the [README.md](./README.md) for detailed documentation
- Review [contracts/FHE_README.md](./contracts/FHE_README.md) for FHE concepts
- Visit [Zama documentation](https://docs.zama.ai/fhevm)
- Explore [Hardhat guides](https://hardhat.org/tutorial)
- Read [Next.js docs](https://nextjs.org/docs)

---

**Happy building! 🚀**

