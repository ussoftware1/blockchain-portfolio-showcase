# Front-End Scaffold

This folder is a lightweight React/Vite scaffold showing how the smart contracts can be connected to a browser DApp.

The UI intentionally stays minimal because the main evidence in this repository is the smart contract logic and testing discipline.

## Suggested workflow

```bash
cd frontend
npm install
npm run dev
```

## Integration notes

- Use `ethers` to connect to MetaMask or another injected wallet.
- Load contract ABIs from Hardhat artifacts after compilation.
- Keep write operations explicit: approve, deposit, buy, resolve, claim, release.
- Display transaction hashes, event logs, and clear pending/error states.
