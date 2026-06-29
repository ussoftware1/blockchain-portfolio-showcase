# Architecture Notes

## Design principles

1. **Readable first:** Contracts are intentionally small and easy to audit manually.
2. **Explicit state transitions:** Each business workflow has clear statuses and guards.
3. **Event-driven tracking:** Important actions emit events for indexers, dashboards, and audit trails.
4. **Withdrawal pattern:** Prediction market payouts are claimed by users instead of pushed automatically.
5. **Test coverage:** Core success and failure flows are covered by Hardhat unit tests.

## Contract overview

### MilestoneEscrow

A funded escrow contract where a client approves and releases milestone payments to a contractor.

Core states:

- Milestone created and funded
- Milestone approved
- Milestone released

### PredictionMarketLite

A simple binary market system with YES/NO pools and proportional payout.

Core states:

- Market created
- Position bought before close time
- Market resolved after close time
- Winner claims payout

### RewardTokenVault

A token vault for time-locked deposits.

Core states:

- Token minted
- User approves vault
- User deposits token amount with lock duration
- User withdraws after unlock time

## Front-end integration

A production DApp would add:

- Wallet connection
- Network validation
- ABI loading
- Contract address configuration by network
- Transaction status handling
- Event log display
- Error mapping for common revert reasons
