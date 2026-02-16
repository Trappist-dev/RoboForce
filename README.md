# RoboForce

Industrial automation and robotics labor displacement exposure instrument built on the Stacks blockchain.

## Overview

RoboForce is a decentralized smart contract platform for tracking and measuring the impact of industrial automation and robotics on labor markets. The platform enables companies to transparently record automation investments, displacement events, and risk assessments while providing stakeholders with visibility into workforce transition dynamics.

## Features

- **Company Registration**: Register companies and track their automation adoption metrics
- **Displacement Event Tracking**: Record and monitor worker displacement events caused by automation
- **Investment Monitoring**: Track automation technology investments and their expected impact
- **Risk Assessment**: Calculate and store automation risk levels based on multiple factors
- **Workforce Analytics**: Monitor workforce changes and automation exposure percentages
- **Transparent Reporting**: Immutable on-chain records of automation's labor market impact
- **Representative Management**: Link company representatives to their organizations

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Name**: RoboForce
- **Network Support**: Mainnet, Testnet, Devnet

### Data Structures

The contract maintains five primary data maps:

1. **Companies**: Core company information including workforce size, automation metrics, and risk levels
2. **Displacement Events**: Individual records of worker displacement incidents
3. **Automation Investments**: Investment records with technology type and job impact estimates
4. **Company Representatives**: Mapping of Stacks addresses to company IDs
5. **Risk Assessments**: Detailed risk metrics for each company

## Installation

### Prerequisites

- Node.js (v14 or higher)
- Clarinet CLI
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd RoboForce
```

2. Navigate to the contract directory:
```bash
cd RoboForce_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a Company

```clarity
(contract-call? .RoboForce register-company
  "Acme Manufacturing"
  "Manufacturing"
  u1000)
```

**Parameters**:
- `name`: Company name (max 100 ASCII characters)
- `industry`: Industry sector (max 50 ASCII characters)
- `total-workforce`: Initial workforce count (must be > 0)

**Returns**: Company ID (uint)

### Record a Displacement Event

```clarity
(contract-call? .RoboForce record-displacement-event
  u50
  "robotics"
  u25000
  true)
```

**Parameters**:
- `workers-affected`: Number of displaced workers (must be > 0)
- `automation-type`: Type of automation (e.g., "robotics", "ai", "software")
- `compensation-provided`: Total compensation amount in micro-STX
- `retraining-offered`: Boolean indicating if retraining programs were provided

**Returns**: Event ID (uint)

### Record Automation Investment

```clarity
(contract-call? .RoboForce record-investment
  u500000
  "industrial-robotics"
  u75)
```

**Parameters**:
- `amount`: Investment amount in micro-STX
- `technology-type`: Type of automation technology
- `expected-job-impact`: Expected number of jobs affected

**Returns**: Investment ID (uint)

### Update Company Workforce

```clarity
(contract-call? .RoboForce update-workforce u950)
```

**Parameters**:
- `new-total`: Updated total workforce count

**Returns**: Boolean success indicator

### Query Company Information

```clarity
(contract-call? .RoboForce get-company u1)
```

**Returns**: Company data including:
- `name`: Company name
- `industry`: Industry sector
- `total-workforce`: Current workforce size
- `automated-positions`: Number of automated positions
- `automation-investment`: Total automation investment
- `risk-level`: Calculated risk level (0-100)
- `registered-at`: Block height at registration
- `last-updated`: Block height of last update
- `is-active`: Active status

### Get Automation Exposure

```clarity
(contract-call? .RoboForce get-automation-exposure u1)
```

**Returns**: Automation exposure percentage (basis points, where 10000 = 100%)

### View Platform Statistics

```clarity
(contract-call? .RoboForce get-total-statistics)
```

**Returns**:
- `total-companies`: Number of registered companies
- `total-workers-tracked`: Total workers affected across all events
- `total-displacement-events`: Total number of displacement events

## Contract Functions Documentation

### Public Functions

#### `register-company`
Registers a new company in the system and associates the caller as the company representative.

**Access**: Anyone (once per address)

#### `record-displacement-event`
Records a worker displacement event for the caller's company. Automatically updates the company's automated positions count.

**Access**: Registered company representatives only

#### `record-investment`
Records an automation technology investment for the caller's company. Updates the company's total investment amount.

**Access**: Registered company representatives only

#### `update-risk-assessment`
Updates risk assessment metrics for a company and calculates the overall risk level using a weighted formula.

**Access**: Contract owner only

**Risk Calculation**:
- 40% displacement rate
- 30% automation velocity
- 30% workforce adaptability (inverted)

#### `update-workforce`
Updates the total workforce count for the caller's company.

**Access**: Registered company representatives only

#### `deactivate-company`
Marks a company as inactive without deleting its historical data.

**Access**: Contract owner only

### Read-Only Functions

#### `get-company`
Retrieves complete company information by company ID.

#### `get-displacement-event`
Retrieves displacement event details by event ID.

#### `get-investment`
Retrieves investment record by investment ID.

#### `get-risk-assessment`
Retrieves risk assessment metrics for a company.

#### `get-automation-exposure`
Calculates and returns the percentage of positions automated (in basis points).

#### `get-total-statistics`
Returns aggregate statistics across the entire platform.

#### `get-company-id-for-sender`
Returns the company ID associated with the calling address.

#### `is-contract-owner`
Checks if the caller is the contract owner.

## Deployment Guide

### Testnet Deployment

1. Configure Testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet integrate
```

3. Deploy the contract:
```bash
clarinet deployments apply --network testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure sufficient STX balance for deployment fees

3. Deploy to Mainnet:
```bash
clarinet deployments apply --network mainnet
```

4. Verify deployment:
```bash
clarinet deployments check --network mainnet
```

### Post-Deployment

- Record the deployed contract address
- Test all public functions with sample data
- Verify read-only functions return expected values
- Document the contract address for client applications

## Security Notes

### Access Control

- **Owner-Only Functions**: `update-risk-assessment` and `deactivate-company` can only be called by the contract owner (deployer)
- **Representative Functions**: Most write functions require the caller to be a registered company representative
- **One Company Per Address**: Each address can only register one company

### Data Validation

- All numeric inputs are validated for positive values where applicable
- Risk assessment metrics are bounded to prevent invalid risk calculations
- Displacement rate capped at 10000 basis points (100%)
- Automation velocity and workforce adaptability capped at 100

### Immutability

- Historical records (displacement events, investments) cannot be modified once created
- Company registration is permanent (can be deactivated but not deleted)
- All updates are timestamped using block height

### Known Limitations

- No mechanism to transfer company representative ownership
- Risk assessments must be manually updated by contract owner
- No automated enforcement of data accuracy
- Historical data cannot be corrected if entered incorrectly

### Best Practices

1. **Accurate Data Entry**: Verify all data before submission as records are immutable
2. **Regular Updates**: Keep workforce counts and metrics current for accurate exposure calculations
3. **Risk Assessment Frequency**: Request regular risk assessments from contract owner
4. **Documentation**: Maintain off-chain documentation linking events to real-world incidents
5. **Privacy Considerations**: Be mindful that all data is publicly visible on-chain

## Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Resource not found (invalid company/event/investment ID)
- `u102`: Resource already exists (duplicate company registration)
- `u103`: Invalid value provided (zero or out-of-range values)
- `u104`: Unauthorized access (not a registered company representative)

## Contributing

Contributions are welcome. Please ensure:

- Code follows Clarity best practices
- All functions include comprehensive comments
- Changes are tested on Testnet before Mainnet deployment
- Security implications are thoroughly reviewed

## License

This project is provided as-is for educational and commercial use. Review all code thoroughly before deployment.

## Support

For questions, issues, or feature requests, please open an issue in the project repository.

---

Built with Clarity on Stacks blockchain.
