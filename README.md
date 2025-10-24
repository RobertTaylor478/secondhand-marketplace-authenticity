# Secondhand Marketplace Authenticity System

A blockchain-based platform that builds trust in secondhand markets by creating verified ownership histories and authenticity certificates for used goods, reducing fraud while supporting sustainable consumption.

## Overview

This system enables confident buying and selling of expensive secondhand items while promoting circular economy principles. It provides transparent item tracking, secure transactions, and verified ownership transfers.

## Features

### Item Provenance Passport
- **Verified Ownership Histories**: Complete chain of custody tracking from original purchase to current owner
- **Authenticity Certificates**: Digital certificates verifying item legitimacy and condition
- **Condition Documentation**: Photo verification and detailed condition reports at each transfer
- **Maintenance Records**: Historical maintenance and repair documentation
- **Recall Tracking**: Automated recall status monitoring and notification
- **Warranty Transfer**: Seamless warranty transfer protocols between owners
- **Market Valuation**: Item valuation guidance and market price analysis
- **Condition Modeling**: Deterioration tracking and value estimation

### Marketplace Transaction Escrow
- **Secure Escrow Services**: Funds held securely until item verification is complete
- **Buyer Protection**: Verification periods and comprehensive return policies
- **Seller Protection**: Dispute resolution procedures tailored to secondhand goods
- **Authentication Services**: Professional authentication integration
- **Condition Disputes**: Fair resolution process for condition disagreements
- **Refund Processing**: Automated refund handling based on dispute outcomes
- **Reputation Systems**: Transparent seller and buyer reputation tracking
- **Insurance Integration**: Built-in shipping and insurance provider connections

## Smart Contracts

### 1. Item Provenance Passport (`item-provenance-passport.clar`)
Creates comprehensive digital records for items including ownership chains, maintenance history, and condition documentation.

**Key Functions:**
- Register new items with original purchase proof
- Transfer ownership with condition verification
- Record maintenance and repairs
- Check recall status
- Update authenticity verification
- Track warranty information

### 2. Marketplace Transaction Escrow (`marketplace-transaction-escrow.clar`)
Protects buyers and sellers through escrow services with verification periods and dispute resolution.

**Key Functions:**
- Create escrow transactions
- Fund escrow accounts
- Complete transactions after verification
- Initiate and resolve disputes
- Process refunds
- Update reputation scores
- Manage authentication requests

## Benefits

- **Reduces Fraud**: Verified ownership histories and authenticity certificates prevent counterfeit items
- **Builds Trust**: Transparent transaction processes and reputation systems
- **Protects Buyers**: Escrow services and return policies ensure safe purchases
- **Protects Sellers**: Secure payment and dispute resolution procedures
- **Promotes Sustainability**: Facilitates circular economy by making secondhand purchases safer
- **Market Confidence**: Professional authentication and condition verification
- **Price Transparency**: Historical pricing data and market analysis

## Use Cases

1. **Luxury Goods**: Designer handbags, watches, jewelry with authenticity concerns
2. **Electronics**: High-value devices with warranty transfers and condition tracking
3. **Collectibles**: Rare items requiring provenance verification
4. **Vehicles**: Complete maintenance records and ownership history
5. **Furniture**: Vintage and antique pieces with authentication needs
6. **Musical Instruments**: Professional equipment with service histories

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain wallet
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd secondhand-marketplace-authenticity

# Install dependencies
npm install

# Check contracts
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create new contract
clarinet contract new <contract-name>

# Check contract syntax
clarinet check

# Run Clarinet console
clarinet console
```

## Testing

The project includes comprehensive test suites for both smart contracts:

```bash
# Run all tests
npm test

# Run specific test file
npm test -- item-provenance-passport.test.ts
```

## Security Considerations

- All ownership transfers require proper verification
- Escrow funds are locked until transaction completion
- Dispute resolution requires evidence submission
- Reputation scores are immutable once recorded
- Authentication results are permanently stored
- Multi-signature support for high-value transactions

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet check`
5. Submit a pull request with detailed description

## License

MIT License - see LICENSE file for details

## Support

For issues, questions, or contributions, please open an issue on the GitHub repository.

## Roadmap

- [ ] Integration with major authentication services
- [ ] Mobile app for item scanning and verification
- [ ] AI-powered condition assessment
- [ ] Multi-chain support
- [ ] Marketplace aggregation features
- [ ] Insurance provider partnerships
- [ ] Carbon footprint tracking for sustainability metrics

---

**Building trust in secondhand markets, one verified transaction at a time.**
