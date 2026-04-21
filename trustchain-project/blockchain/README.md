# 🔗 TrustChain - Decentralized Fake Job Detection System

[![Solidity](https://img.shields.io/badge/Solidity-0.8.19-green)](https://soliditylang.org/)
[![Network](https://img.shields.io/badge/Network-Sepolia-blue)](https://sepolia.etherscan.io/)

## 📋 Overview

TrustChain is a decentralized system that verifies job authenticity using **cryptographic verification** on the Sepolia Ethereum Testnet.

## 🚀 Quick Start

```bash
npm install
npx hardhat compile
npx hardhat test
npx hardhat run scripts/deploy.js --network sepolia
```

## 📦 Smart Contract Functions

| Function | Purpose | Cost |
|----------|---------|------|
| `whitelistRecruiter()` | Add verified company | Free |
| `stake()` | Lock stake to post | 0.01 SepoliaETH |
| `postJob()` | Create job listing | 0.0005 SepoliaETH |
| `verifyJob()` | Check authenticity | Free |
| `reportJob()` | Flag fraud | Free |

## 🌐 Network Information

- **Network**: Sepolia Testnet
- **Chain ID**: 11155111
- **Currency**: SepoliaETH (free from faucets)

## 💰 Getting Free SepoliaETH

- [Alchemy Sepolia Faucet](https://sepoliafaucet.com)
- [Infura Sepolia Faucet](https://www.infura.io/faucet/sepolia)

## 📄 License

MIT

## 👤 Author

**Giri2412** - [GitHub](https://github.com/Giri2412)