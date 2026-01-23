A blockchain-based solution for tokenizing scrap metal batches, enabling secure and transparent transactions between collection points, verified buyers, and recycling plants. This smart contract eliminates fraud and creates an organized marketplace for industrial scrap metal recycling.

## ✨ Key Features

- 🔒 **Secure Batch Verification**: Every scrap metal batch is tokenized and verified
- 💰 **Direct Token Payments**: Seamless STX transactions between parties
- 🏢 **Multi-Party Integration**: Collection points, recycling plants, and verified buyers
- 📊 **Transparent Tracking**: Complete audit trail from collection to processing
- ⚡ **Fraud Prevention**: Verification requirements and access controls
- 🔄 **Batch Cancellation**: Collection points can cancel unverified batches for better data management
- 💰 **Dynamic Pricing**: Collection points can adjust batch prices before verification for market adaptability
- 🏷️ **Auction System**: Verified collection points can initiate auctions for their batches, allowing competitive bidding among verified buyers to determine market-driven pricing
- 🔐 **Escrow System**: Secure escrow mechanism for batch purchases, holding funds until collection points confirm delivery, reducing transaction risks and enhancing trust

## 🚀 Quick Start

### User Registration

**Collection Points** 🏗️
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization register-collection-point "Steel Yard Inc" "123 Industrial Ave")
```

**Recycling Plants** 🔄
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization register-recycling-plant "GreenMetal Corp" "RP-2024-001")
```

**Buyers** 🏢
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization register-buyer "MetalTech Solutions")
```

### Core Operations

**Create Scrap Batch** 📦
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization create-scrap-batch "steel" u1000 u50)
```

**Purchase Batch** 💳
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization purchase-batch u1)
```

**Process at Plant** ⚙️
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization process-at-plant u1)
```

**Cancel Batch** 🗑️
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization cancel-batch u1)
```

**Update Batch Price** 💰
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization update-batch-price u1 u60)
```

**Start Auction** 🏷️
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization start-auction u1 u500 u100)
```

**Place Bid** 💰
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization place-bid u1 u600)
```

**End Auction** ⏰
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization end-auction u1)
```

**Purchase with Escrow** 🔐
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization purchase-batch-with-escrow u1)
```

**Release Escrow** ✅
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization release-escrow u1)
```

**Refund Escrow** ↩️
```clarity
(contract-call? .Industrial-Scrap-Metal-Recycling-Tokenization refund-escrow u1)
```

## 🛠️ Contract Functions

### Registration Functions
| Function | Description | Access |
|----------|-------------|--------|
| `register-collection-point` | Register as collection point | Public |
| `register-recycling-plant` | Register as recycling plant | Public |
| `register-buyer` | Register as verified buyer | Public |

### Admin Functions
| Function | Description | Access |
|----------|-------------|--------|
| `verify-collection-point` | Verify collection point | Owner only |
| `verify-recycling-plant` | Verify recycling plant | Owner only |
| `verify-buyer` | Verify buyer | Owner only |
| `verify-scrap-batch` | Verify scrap batch | Owner only |

### Core Functions
| Function | Description | Access |
|----------|-------------|--------|
| `create-scrap-batch` | Create new scrap batch | Verified collection points |
| `purchase-batch` | Purchase verified batch | Verified buyers |
| `process-at-plant` | Process purchased batch | Verified plants |
| `cancel-batch` | Cancel unverified batch | Verified collection points |
| `update-batch-price` | Update price of unverified batch | Verified collection points |
| `start-auction` | Start auction for batch | Verified collection points |
| `place-bid` | Place bid on auction | Verified buyers |
| `end-auction` | End auction and finalize sale | Public |
| `purchase-batch-with-escrow` | Purchase batch with escrow protection | Verified buyers |
| `release-escrow` | Release funds to collection point | Verified collection points |
| `refund-escrow` | Refund buyer and cancel purchase | Owner only |

### Read Functions
| Function | Description |
|----------|-------------|
| `get-batch` | Get batch details |
| `get-collection-point` | Get collection point info |
| `get-recycling-plant` | Get plant info |
| `get-buyer` | Get buyer info |
| `get-auction` | Get auction details |
| `get-escrow` | Get escrow details |
| `is-*-verified` | Check verification status |

## 🔄 Workflow

1. **Registration** 📝: All parties register with the contract
2. **Verification** ✅: Contract owner verifies legitimate participants  
3. **Batch Creation** 📦: Collection points create tokenized scrap batches and can update prices before verification
4. **Batch Verification** 🔍: Owner verifies batch authenticity
5. **Purchase** 💰: Verified buyers purchase batches with STX, participate in auctions, or use escrow for secure transactions
6. **Processing** ⚙️: Recycling plants process purchased materials

## 🛡️ Security Features

- ✅ Role-based access control
- ✅ Verification requirements for all participants
- ✅ Prevention of self-purchases
- ✅ Batch authenticity verification
- ✅ Automatic payment processing
- ✅ Batch cancellation safeguards
- ✅ Escrow protection for secure transactions

## 📋 Error Codes

| Code | Description |
|------|-------------|
| u100 | Not authorized |
| u101 | Batch not found |
| u102 | Insufficient funds |
| u103 | Batch already sold |
| u104 | Invalid weight |
| u105 | User not verified |
| u106 | Invalid price |
| u107 | Batch not verified |
| u108 | Cannot self purchase |
| u109 | Batch already cancelled |
| u110 | Auction not started |
| u111 | Auction ended |
| u112 | Bid too low |
| u113 | Auction active |

## 🧪 Testing

Run contract tests using Clarinet:

```bash
clarinet test
```

## 📄 License

This project is open source and available under the MIT License.

---

Built with ❤️ for sustainable metal recycling 🌍
