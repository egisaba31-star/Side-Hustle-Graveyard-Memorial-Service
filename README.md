# Side-Hustle-Graveyard-Memorial-Service

Commemorates abandoned Etsy shops, dormant dropshipping stores, and NFT projects we don't discuss.

## Overview

The Side-Hustle-Graveyard-Memorial-Service is a blockchain-based memorial system built on the Stacks blockchain using Clarity smart contracts. This project provides a humorous yet functional way to track and commemorate the countless side projects, business ventures, and entrepreneurial dreams that never quite made it to success.

## Purpose

This system serves as a digital monument to:
- Abandoned e-commerce ventures
- Dormant dropshipping stores  
- NFT projects that shall remain unnamed
- Unused domain names gathering dust
- Tutorial courses purchased but never completed

## Smart Contracts

### 1. Domain Name Hoarding Intervention System

This contract monitors and tracks unused domain name renewals, providing intervention alerts when your domain hoarding habits exceed reasonable limits (specifically, when they cost more than your monthly coffee budget).

**Key Features:**
- Track domain names and their renewal costs
- Set personalized coffee budget thresholds
- Receive intervention alerts when domain costs exceed limits
- Monitor total spending on unused domains
- Domain status tracking (active/abandoned)

### 2. Tutorial Hell Escape Velocity Meter

This contract measures your progress (or lack thereof) in actually shipping products versus endlessly consuming educational content. It calculates your "escape velocity" from tutorial hell by tracking courses started against projects actually completed.

**Key Features:**
- Log tutorial courses and their completion status
- Track actual projects shipped to production
- Calculate tutorial-to-shipped ratio
- Determine if you've achieved escape velocity
- Monitor overall productivity metrics

## Technology Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Version Control:** Git/GitHub

## Project Structure

```
Side-Hustle-Graveyard-Memorial-Service/
├── contracts/
│   ├── domain-name-hoarding-intervention-system.clar
│   └── tutorial-hell-escape-velocity-meter.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/egisaba31-star/Side-Hustle-Graveyard-Memorial-Service.git
cd Side-Hustle-Graveyard-Memorial-Service
```

2. Install dependencies:
```bash
npm install
```

3. Run Clarinet checks:
```bash
clarinet check
```

### Development

To run the test suite:
```bash
clarinet test
```

To start a local development console:
```bash
clarinet console
```

## Usage

### Domain Name Hoarding Intervention System

```clarity
;; Set your coffee budget threshold
(contract-call? .domain-name-hoarding-intervention-system set-coffee-budget u5000)

;; Register a domain
(contract-call? .domain-name-hoarding-intervention-system register-domain "my-awesome-startup.com" u1200)

;; Check intervention status
(contract-call? .domain-name-hoarding-intervention-system needs-intervention tx-sender)
```

### Tutorial Hell Escape Velocity Meter

```clarity
;; Log a tutorial course
(contract-call? .tutorial-hell-escape-velocity-meter add-tutorial "Advanced React Masterclass" u4999)

;; Ship a project
(contract-call? .tutorial-hell-escape-velocity-meter ship-project "My Todo App" "https://github.com/user/todo-app")

;; Check escape velocity
(contract-call? .tutorial-hell-escape-velocity-meter calculate-escape-velocity tx-sender)
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - feel free to use this code to memorialize your own failed side hustles.

## Acknowledgments

This project is dedicated to entrepreneurs everywhere who have:
- Started 47 Shopify stores
- Bought domains they'll "definitely use someday"
- Completed 3% of their Udemy course library
- Minted NFTs that are now worth less than the gas fees

Remember: Failure is just success in progress... or so we tell ourselves.

## Contact

GitHub: [@egisaba31-star](https://github.com/egisaba31-star)

---

*"In memory of all the side hustles that could have been."*
