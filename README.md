# Blockchain Portfolio Showcase

A GitHub-ready evidence repository for blockchain evaluation. It contains self-contained Solidity examples, Hardhat tests, architecture notes, and a short one-page project summary. It is designed to be shared as a single public repository link during proposal or roster evaluation.

This repository intentionally contains no CV, no email, no phone number, and no personal contact details.

## What is included

| Area | Evidence |
|---|---|
| Smart contracts | Solidity contracts for escrow, staking/vault logic, and a lightweight prediction market |
| Testing | Hardhat unit tests covering deposits, releases, resolution, and claim flows |
| DApp/front-end readiness | Minimal React/Vite front-end scaffold with integration notes |
| Documentation | Architecture notes, security checklist, and one-page project summary |
| Demo placeholders | Folder for screenshots or short recordings after upload |

## Highlighted blockchain specialties

- Solidity smart contract design
- Hardhat project setup and automated testing
- Escrow and milestone-payment workflows
- Token vault and staking-style accounting
- Prediction-market style settlement logic
- DApp front-end integration planning
- Security-focused development: access control, input validation, event logging, and withdrawal patterns

## Repository structure

```text
.
├── contracts/
│   ├── MilestoneEscrow.sol
│   ├── PredictionMarketLite.sol
│   └── RewardTokenVault.sol
├── test/
│   ├── MilestoneEscrow.test.js
│   ├── PredictionMarketLite.test.js
│   └── RewardTokenVault.test.js
├── scripts/
│   └── deploy-local.js
├── frontend/
│   ├── README.md
│   ├── package.json
│   └── src/App.jsx
├── docs/
│   ├── ONE_PAGE_PROJECT_SUMMARY.md
│   ├── ARCHITECTURE_NOTES.md
│   ├── SECURITY_CHECKLIST.md
│   └── SCREENSHOTS_AND_DEMOS.md
├── hardhat.config.js
├── package.json
└── README.md
```

## How to run the smart contract tests

```bash
npm install
npm test
```

## How to deploy locally

```bash
npx hardhat node
npx hardhat run scripts/deploy-local.js --network localhost
```

## Notes for evaluators

The contracts are intentionally compact and readable, so the business logic can be reviewed quickly. They are not presented as audited production contracts. The focus is to show implementation style, testing discipline, and ability to translate product requirements into blockchain components.
