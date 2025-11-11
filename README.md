# Clinical Research Adverse Event Expedited Reporting

A blockchain-based trial safety platform for identifying serious adverse events, coordinating urgent regulatory submissions, and ensuring sponsor notification through transparent smart contract automation.

## Overview

This system provides a decentralized solution for managing adverse event reporting in clinical trials. It enables research sites to identify serious adverse events (SAEs), assess causality, prepare expedited reports, submit to regulators, and notify sponsors promptly while maintaining complete audit trails for regulatory compliance.

## Features

### Core Functionality

- **Adverse Event Identification**: Capture and classify adverse events based on severity and expectedness
- **Causality Assessment**: Evaluate relationship between study intervention and adverse events
- **Expedited Report Preparation**: Generate standardized regulatory reports for serious events
- **Regulatory Submission Tracking**: Monitor submission status to IRBs, FDA, and other authorities
- **Sponsor Notification**: Automatic notification workflows for reportable events
- **Timeline Compliance**: Track regulatory submission deadlines (7-day, 15-day requirements)
- **Follow-up Management**: Track event outcomes and submit follow-up reports
- **Safety Signal Detection**: Aggregate events across subjects for pattern recognition

### Smart Contract Capabilities

- Immutable adverse event records with complete audit trail
- Automated causality determination workflows
- Transparent regulatory submission tracking
- Verifiable sponsor notification timestamps
- Compliance monitoring for reporting timelines
- Multi-stakeholder access with role-based permissions

## Architecture

### Smart Contracts

- **expedited-reporting-coordinator**: Main contract handling adverse event reporting, causality assessment, regulatory submissions, and sponsor notifications

### Data Structures

- **Adverse Events**: Complete event records with severity, onset, resolution, and outcomes
- **Causality Assessments**: Investigator evaluations of event relationship to study drug
- **Regulatory Submissions**: Tracking reports to FDA, IRB, and international authorities
- **Sponsor Notifications**: Timestamped notification records with acknowledgment tracking
- **Subjects**: Study participant registry with safety profiles
- **Follow-up Reports**: Subsequent event updates and outcome information

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- Stacks wallet for deployment

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Clinical-research-adverse-event-expedited-reporting
```

2. Install dependencies:
```bash
npm install
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage

### Reporting an Adverse Event

```clarity
(contract-call? .expedited-reporting-coordinator report-adverse-event
  u1001          ;; subject-id
  "Severe allergic reaction"
  u3             ;; severity (1=mild, 2=moderate, 3=severe, 4=life-threatening, 5=death)
  u1734567890    ;; onset-timestamp
  true)          ;; is-serious
```

### Assessing Causality

```clarity
(contract-call? .expedited-reporting-coordinator assess-causality
  u1             ;; event-id
  u3             ;; causality (1=unrelated, 2=unlikely, 3=possible, 4=probable, 5=definite)
  "Temporal relationship consistent with drug exposure")
```

### Submitting to Regulators

```clarity
(contract-call? .expedited-reporting-coordinator submit-to-regulator
  u1             ;; event-id
  "FDA"
  "IND-12345-SAE-001"
  u1734654290)   ;; submission-timestamp
```

### Notifying Sponsor

```clarity
(contract-call? .expedited-reporting-coordinator notify-sponsor
  u1             ;; event-id
  "Serious adverse event notification - Protocol ABC-123"
  u1734568000)   ;; notification-timestamp
```

## Contract Functions

### Public Functions

- `enroll-subject`: Register study participant for safety tracking
- `report-adverse-event`: Document new adverse event
- `assess-causality`: Evaluate event relationship to study intervention
- `update-event-status`: Change event status (ongoing, resolved, fatal)
- `submit-to-regulator`: Record regulatory submission
- `notify-sponsor`: Send sponsor notification
- `submit-follow-up`: Provide event outcome updates
- `mark-event-resolved`: Close event with final outcome
- `record-acknowledgment`: Document sponsor receipt of notification

### Read-Only Functions

- `get-adverse-event`: Retrieve complete event details
- `get-subject-events`: View all events for a participant
- `get-causality-assessment`: Check causality evaluation
- `get-regulatory-submissions`: List all submissions for an event
- `get-sponsor-notifications`: View notification history
- `get-pending-submissions`: List events requiring regulatory filing
- `get-overdue-reports`: Identify timeline compliance issues
- `get-safety-summary`: Aggregate safety statistics

## Testing

Run the complete test suite:

```bash
npm test
```

Run specific test file:

```bash
clarinet test tests/expedited-reporting-coordinator_test.ts
```

## Deployment

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production parameters
2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Considerations

- Only authorized personnel can report and assess adverse events
- Event records are immutable once submitted to regulators
- Causality assessments require investigator authorization
- Sponsor notifications are timestamped and verifiable
- Complete audit trail for regulatory inspections
- Role-based access control for data modification

## Regulatory Compliance

This system supports compliance with:

- FDA 21 CFR Part 312 (IND Safety Reporting)
- ICH E2A Guidelines (Clinical Safety Data Management)
- EU Clinical Trials Regulation (EU CTR 536/2014)
- ICH E2B (Electronic Transmission of ICSRs)
- GCP Guidelines (ICH E6-R2)

### Reporting Timelines

- **Fatal/Life-threatening SAEs**: 7 calendar days (initial) + 8 days (follow-up)
- **Other Serious Events**: 15 calendar days
- **Annual Safety Reports**: Per protocol requirements
- **IND Safety Reports**: Per FDA regulations

## Roadmap

- [ ] Integration with electronic data capture (EDC) systems
- [ ] Automated MedDRA coding for adverse events
- [ ] Real-time safety signal detection algorithms
- [ ] E2B(R3) XML generation for regulatory submissions
- [ ] Dashboard for Data Safety Monitoring Boards (DSMB)
- [ ] Multi-language support for international trials

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For issues and questions:
- Open an issue in the GitHub repository
- Contact the development team
- Review documentation at [docs link]

## Acknowledgments

Built with Clarinet and the Stacks blockchain infrastructure to provide transparent, secure adverse event reporting for clinical research operations, ensuring patient safety and regulatory compliance.
