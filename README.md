A blockchain-based transparent registry system for tracking endangered species and conservation projects on the Stacks blockchain using Clarity smart contracts.

## Overview

The Wildlife Conservation Registry provides an immutable, transparent platform for documenting endangered species populations, conservation efforts, and project funding. This system ensures accountability and enables stakeholders to verify conservation activities and their impact on wildlife populations.

## Core Features

### Species Management
- Register endangered species with detailed biological and habitat information
- Track population counts and conservation status updates over time
- Record geographic distribution and habitat details
- Maintain species classification and threat levels

### Conservation Projects
- Create and manage conservation projects linked to specific species
- Track project goals, timelines, and required funding
- Record project milestones and achievements
- Document project locations and scope

### Population Monitoring
- Log population observations with timestamps and locations
- Track population trends and changes over time
- Record observer information for data verification
- Monitor population health indicators

### Funding and Resources
- Track financial contributions to conservation projects
- Record resource allocation and utilization
- Monitor project budget status
- Verify transparent fund distribution

## Data Structures

### Species Records
Each species entry contains:
- Unique species identifier
- Scientific and common names
- Current conservation status
- Population estimates
- Habitat information
- Registration timestamp
- Last update information

### Conservation Projects
Project records include:
- Project identifier
- Associated species
- Project description and goals
- Timeline and milestones
- Funding requirements
- Current status
- Project lead information

### Population Observations
Observation entries track:
- Species identifier
- Observation timestamp
- Location coordinates
- Population count
- Observer credentials
- Health indicators
- Environmental conditions

## Access Control

The system defines multiple user roles:
- **Admin**: Overall system management and verification
- **Conservationist**: Register species and manage projects
- **Observer**: Submit population observations
- **Contributor**: View data and support projects

## Smart Contract Functions

### Species Registration
- Register new endangered species
- Update species information
- Modify conservation status

### Project Management
- Create conservation projects
- Update project progress
- Record project completion

### Population Tracking
- Submit observation data
- Query population trends
- Generate status reports

### Data Queries
- Retrieve species information
- List active projects
- View population history
- Access funding records

## Usage

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for transactions
- Access credentials for appropriate role

### Deployment

```bash
clarinet check
clarinet test
clarinet integrate
```

### Interacting with the Contract

View species data:
```clarity
(get-species-info u1)
```

Register new species (conservationist role required):
```clarity
(register-species "Panthera tigris" "Bengal Tiger" "Critically Endangered" u2500)
```

Submit population observation:
```clarity
(record-observation u1 u2650 "Sundarbans Reserve" "stable-population")
```

## Data Integrity

All records are immutable once written to the blockchain. Updates create new entries with timestamps, preserving the complete history of conservation efforts and population changes.

## Privacy Considerations

While ensuring transparency, the system protects sensitive information:
- Precise animal locations are generalized to regions
- Observer personal details are kept confidential
- Funding contributor information respects privacy preferences

## Benefits

1. **Transparency**: All conservation activities are publicly verifiable
2. **Accountability**: Immutable records prevent data manipulation
3. **Coordination**: Centralized information aids conservation efforts
4. **Trust**: Blockchain verification builds stakeholder confidence
5. **Historical Record**: Complete timeline of conservation activities

## Future Enhancements

- Integration with IoT wildlife tracking devices
- Multi-signature approval for critical updates
- Automated alerts for population threshold breaches
- Cross-border conservation project coordination
- NFT-based endangered species awareness campaigns

## Technical Details

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test framework

## Contributing

This is an open conservation initiative. Contributions and feedback from wildlife conservation professionals, blockchain developers, and environmental organizations are welcome.

## License

This project is dedicated to wildlife conservation efforts worldwide.
