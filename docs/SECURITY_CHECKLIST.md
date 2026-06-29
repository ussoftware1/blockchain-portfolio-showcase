# Security Checklist

These checks are included to show the development approach used before moving smart contracts toward production.

## Access control

- Verify owner/client-only functions.
- Confirm privileged functions cannot be called by normal users.
- Keep admin responsibilities limited and documented.

## Funds handling

- Validate deposits and funding amounts.
- Use pull-based withdrawals where suitable.
- Confirm state is updated before external calls.
- Test failure paths and repeated claim/release attempts.

## Input validation

- Reject zero values where they create invalid state.
- Reject invalid addresses.
- Check array length consistency.
- Check market close times and milestone identifiers.

## State transitions

- Prevent double release.
- Prevent double claim.
- Prevent actions after market resolution.
- Prevent withdrawals before unlock time.

## Production hardening recommended

- Independent audit before mainnet deployment.
- Formal test coverage reporting.
- Fuzz testing for accounting edge cases.
- Oracle integration review for real prediction markets.
- Upgradeability review if proxy patterns are introduced.
- Gas profiling for high-volume usage.
