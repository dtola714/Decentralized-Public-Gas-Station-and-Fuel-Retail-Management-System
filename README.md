# Decentralized Public Gas Station and Fuel Retail Management System

A comprehensive blockchain-based system for managing fuel retail operations, ensuring compliance, safety, and environmental protection through smart contracts.

## System Overview

This system consists of five interconnected smart contracts that manage different aspects of fuel retail operations:

### 1. Fuel Retail Licensing Contract (`fuel-retail-licensing.clar`)
- Issues and manages permits for gasoline stations
- Tracks license status and expiration dates
- Monitors compliance with regulatory requirements
- Handles license renewals and revocations

### 2. Underground Tank Monitoring Contract (`underground-tank-monitoring.clar`)
- Tracks fuel storage tanks for leaks and environmental contamination
- Records tank inspections and maintenance
- Monitors tank capacity and fuel levels
- Alerts for potential environmental hazards

### 3. Fuel Quality Testing Contract (`fuel-quality-testing.clar`)
- Ensures gasoline and diesel meet octane and additive requirements
- Records quality test results
- Tracks batch numbers and fuel sources
- Maintains compliance with fuel standards

### 4. Price Monitoring Compliance Contract (`price-monitoring-compliance.clar`)
- Tracks fuel pricing across stations
- Prevents price gouging during emergencies
- Monitors price fluctuations and market conditions
- Enforces pricing regulations

### 5. Fire Safety Inspection Contract (`fire-safety-inspection.clar`)
- Conducts regular safety inspections of fuel dispensing equipment
- Tracks safety compliance scores
- Schedules and records inspection results
- Manages safety certifications

## Key Features

- **Decentralized Governance**: No single point of control
- **Transparent Operations**: All activities recorded on blockchain
- **Automated Compliance**: Smart contract enforcement of regulations
- **Real-time Monitoring**: Continuous tracking of operations
- **Environmental Protection**: Proactive leak detection and monitoring

## Data Structures

### Station Information
- Station ID, owner, location coordinates
- License status and expiration dates
- Compliance scores and violation history

### Tank Monitoring
- Tank specifications and capacity
- Leak detection status and environmental readings
- Maintenance schedules and inspection records

### Quality Testing
- Fuel batch information and test results
- Octane ratings and additive compliance
- Testing schedules and certification status

### Price Monitoring
- Current fuel prices and historical data
- Emergency pricing controls and thresholds
- Market condition indicators

### Safety Inspections
- Equipment inspection schedules and results
- Safety certification status
- Violation tracking and remediation

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for transactions

### Installation

1. Clone the repository
2. Install dependencies: `npm install`
3. Run tests: `npm test`
4. Deploy contracts: `clarinet deploy`

### Usage

Each contract provides public functions for:
- Registration and licensing
- Data submission and updates
- Compliance checking
- Reporting and analytics

## Testing

The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for cross-contract interactions
- Edge case and error handling tests

## Compliance and Regulations

The system is designed to support various regulatory frameworks:
- Environmental protection standards
- Fire safety codes
- Fuel quality specifications
- Price monitoring regulations
- Licensing requirements

## Contributing

Please read the PR-DETAILS.md file for contribution guidelines and development standards.

## License

This project is licensed under the MIT License.
