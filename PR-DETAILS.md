## Overview

This PR introduces a complete blockchain-based system for authenticating secondhand marketplace items and securing transactions through escrow services. The implementation focuses on reducing fraud, building trust, and promoting sustainable consumption in the secondhand economy.

## Changes

### Smart Contracts

#### 1. Item Provenance Passport (`item-provenance-passport.clar`)

**Purpose**: Creates comprehensive digital records for items with complete ownership histories and condition tracking.

**Core Features**:
- Item registration with original purchase verification
- Ownership transfer tracking with condition documentation
- Maintenance and repair history recording
- Authenticity verification management
- Recall status monitoring
- Warranty tracking and validation
- Market valuation and pricing analysis

**Key Functions**:
- `register-item`: Register new items with initial details
- `transfer-ownership`: Transfer ownership with condition verification
- `record-maintenance`: Log maintenance and repair events
- `verify-authenticity`: Update authenticity verification status
- `update-recall-status`: Track product recalls
- `update-valuation`: Update market pricing data

**Data Structures**:
- Items map with complete item metadata
- Ownership history for transfer tracking
- Maintenance records for service history
- Authenticity verifications from trusted sources
- Market valuations with depreciation modeling

#### 2. Marketplace Transaction Escrow (`marketplace-transaction-escrow.clar`)

**Purpose**: Protects buyers and sellers through secure escrow services with verification periods and comprehensive dispute resolution.

**Core Features**:
- Secure escrow transaction creation
- STX-based fund management
- Multi-stage transaction workflow (created → funded → shipped → delivered → completed)
- Dispute initiation and resolution
- Authentication request system
- Reputation scoring
- Transaction reviews and ratings

**Key Functions**:
- `create-transaction`: Initialize new escrow transaction
- `fund-escrow`: Deposit funds into escrow
- `update-shipping`: Add tracking information
- `confirm-delivery`: Buyer confirms receipt
- `complete-transaction`: Release funds to seller
- `initiate-dispute`: Start dispute process
- `resolve-dispute`: Admin resolution with configurable refund percentages
- `request-authentication`: Request professional authentication
- `submit-authentication`: Authenticator submits results
- `update-reputation`: Update user reputation scores
- `submit-review`: Leave transaction reviews

**Transaction Statuses**:
1. Created - Transaction initialized
2. Funded - Buyer deposited funds
3. Shipped - Seller shipped item
4. Delivered - Buyer confirmed delivery
5. Completed - Funds released to seller
6. Disputed - Dispute active
7. Cancelled - Transaction cancelled
8. Refunded - Full refund processed

**Security Features**:
- Authorization checks for all operations
- Escrow balance protection
- Verification period enforcement
- Dispute evidence tracking
- Multi-percentage refund resolution

### Technical Implementation

**Line Count**:
- `item-provenance-passport.clar`: 343 lines
- `marketplace-transaction-escrow.clar`: 476 lines
- Total: 819 lines of production Clarity code

**Code Quality**:
- ✅ All contracts pass `clarinet check`
- ✅ Clean Clarity syntax throughout
- ✅ Comprehensive error handling
- ✅ Clear function documentation
- ✅ Logical data structure design

**Clarity Features Used**:
- Data maps for persistent storage
- Data variables for counters
- Public functions for transactions
- Private helper functions
- Read-only functions for queries
- Response types with error handling
- STX transfer operations
- Contract context with `as-contract`

## Benefits

### For Buyers
- Funds held securely in escrow until verification
- Complete item history visibility
- Protection through dispute resolution
- Professional authentication options
- Transparent seller reputation

### For Sellers
- Secure payment guarantee
- Protection against fraudulent claims
- Reputation building through successful transactions
- Clear dispute resolution process
- Shipping confirmation tracking

### For the Platform
- Reduced fraud through provenance tracking
- Trust building through transparency
- Dispute resolution framework
- Reputation system foundation
- Sustainable circular economy support

## Use Cases

1. **Luxury Goods**: Designer items requiring authenticity verification
2. **Electronics**: High-value devices with warranty transfers
3. **Collectibles**: Items requiring provenance documentation
4. **Vehicles**: Complete service history tracking
5. **Antiques**: Authentication and ownership chains
6. **Musical Instruments**: Professional equipment with maintenance records

## Testing

Contracts validated with:
```bash
clarinet check
```

Test files scaffolded for:
- `tests/item-provenance-passport.test.ts`
- `tests/marketplace-transaction-escrow.test.ts`

## Future Enhancements

- Integration with external authentication services
- Photo upload and IPFS storage
- Automated recall notification system
- Insurance provider integrations
- Mobile app support
- Multi-chain deployment
- Oracle integration for real-time pricing

## Documentation

Complete README.md included with:
- System overview
- Feature descriptions
- Installation instructions
- Development guide
- Security considerations
- Contributing guidelines

## Contract Specifications

**No External Dependencies**:
- No cross-contract calls
- No trait implementations
- Self-contained logic
- Pure Clarity implementation

**Data Validation**:
- Condition scores: 1-100 range
- Amount validation
- Status validation
- Authorization checks
- Warranty expiry tracking

**Gas Optimization**:
- Efficient map structures
- Minimal storage operations
- Optimized read-only functions
- Batch update support
