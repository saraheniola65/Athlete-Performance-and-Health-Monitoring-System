# Athlete Performance and Health Monitoring System

A comprehensive blockchain-based system for securely tracking athlete performance metrics, medical records, and anti-doping compliance using Clarity smart contracts.

## Overview

This system provides a decentralized platform for managing athlete data with the following key features:

- **Secure Data Management**: Athlete profiles, performance metrics, and medical records stored on-chain
- **Permission-Based Access**: Granular control over who can access different types of athlete data
- **Anti-Doping Compliance**: Transparent tracking of testing records and compliance status
- **Performance Analytics**: Historical tracking of training data and performance improvements
- **Medical Record Management**: Secure storage and sharing of injury history and health data

## System Architecture

The system consists of five interconnected Clarity smart contracts:

### 1. Athlete Management Contract (`athlete-management.clar`)
- Athlete registration and profile management
- Basic demographic and contact information
- Athlete status tracking (active, retired, suspended)

### 2. Performance Metrics Contract (`performance-metrics.clar`)
- Training session data recording
- Performance benchmarks and improvements
- Historical performance analytics
- Sport-specific metrics tracking

### 3. Medical Records Contract (`medical-records.clar`)
- Injury history and treatment records
- Medical clearance status
- Health monitoring data
- Recovery timeline tracking

### 4. Data Sharing Contract (`data-sharing.clar`)
- Permission management for data access
- Role-based access control (coaches, medical staff, officials)
- Consent management for data sharing
- Audit trail for data access

### 5. Anti-Doping Compliance Contract (`anti-doping.clar`)
- Drug testing records and results
- Compliance status tracking
- Violation history and sanctions
- Testing schedule management

## Key Features

### Security & Privacy
- All sensitive data encrypted and stored on-chain
- Permission-based access ensures only authorized personnel can view specific data
- Immutable audit trail for all data modifications

### Transparency
- Public verification of anti-doping compliance
- Transparent athlete development tracking
- Open access to performance statistics (with athlete consent)

### Compliance
- Automated anti-doping compliance monitoring
- Integration with testing protocols
- Regulatory reporting capabilities

### Data Integrity
- Blockchain-based immutable records
- Cryptographic verification of all data entries
- Tamper-proof medical and performance records

## Smart Contract Functions

### Core Operations
- `register-athlete`: Register new athlete profiles
- `update-performance`: Record training and performance data
- `add-medical-record`: Store medical information securely
- `grant-access`: Manage data sharing permissions
- `record-test-result`: Log anti-doping test results

### Query Functions
- `get-athlete-profile`: Retrieve athlete information
- `get-performance-history`: Access performance metrics
- `check-compliance-status`: Verify anti-doping compliance
- `get-medical-clearance`: Check medical status

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js 18+ for testing
- Stacks wallet for contract deployment

### Installation

1. Clone the repository
2. Install dependencies: `npm install`
3. Run tests: `npm test`
4. Deploy contracts: `clarinet deploy`

### Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
npm test                    # Run all tests
npm run test:watch         # Run tests in watch mode
npm run test:coverage      # Generate coverage report
\`\`\`

## Usage Examples

### Registering an Athlete
```clarity
(contract-call? .athlete-management register-athlete 
  "John Doe" 
  u25 
  "Swimming" 
  "john.doe@email.com")
