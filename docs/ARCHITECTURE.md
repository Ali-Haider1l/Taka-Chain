# Architecture (proposed)

## Goal

Build an independent Layer-1 network with Ethereum Virtual Machine compatibility so Solidity contracts and common EVM developer tools can be used. TAKA is intended to be the native gas and staking asset.

## Initial technology direction

The current proposal is to evaluate **Cosmos SDK + Cosmos EVM + CometBFT**. This stack is designed for custom Layer-1 chains and documents Solidity execution, Ethereum JSON-RPC, and EVM wallet compatibility. This is a proposal, not a production approval: upstream Cosmos EVM currently documents v0.x releases and ongoing audit/stability work. Pin an exact version and complete a security and maintenance review before relying on it. See [ADR 0001](decisions/0001-evm-stack.md).

## Components

1. **Consensus and validator layer** — Proof of Stake using a maintained consensus engine; define validator admission, staking, slashing, unbonding, finality, upgrades, and emergency recovery.
2. **Execution layer** — EVM execution, transaction pool, account state, gas accounting, logs, and Ethereum JSON-RPC.
3. **Native asset and supply control** — TAKA is the native gas/staking denomination. Genesis allocation and every later issuance path must enforce the 21,000,000 TAKA maximum supply. A wrapped ERC-20 is not a substitute for the native coin.
4. **Genesis and chain configuration** — unique EVM chain ID and chain identifier, genesis allocations, fork schedule, gas parameters, bootnodes, and trusted checkpoint policy. Values must be generated and tested, not guessed.
5. **Node operations** — reproducible builds, signed releases, metrics, logs, backups, peer diversity, and documented upgrade procedures.
6. **Ecosystem** — explorer/indexer, wallet configuration, testnet-only faucets, Solidity templates, SDK examples, and eventually audited bridges/DEX infrastructure.

## Security boundaries

- Do not create a custom consensus algorithm for the first release.
- Do not launch with a single operator controlling all validators.
- Do not expose validator signing keys to web services or source control.
- Use hardware-backed or isolated key custody for production validators.
- Require independent audits and a public testnet before mainnet.
- Bridges are out of scope for the initial network; cross-chain bridges materially expand the attack surface.

## Decisions still open

- Exact upstream versions and client maintenance/upgrade policy.
- Validator governance, minimum stake, slashing, unbonding, and reward reserve.
- EVM chain ID and network identifiers.
- Genesis distribution and vesting schedule.
- Fee split, burn policy, block time, gas limit, and finality targets.
- Upgrade governance, emergency pause/recovery authority, and decentralization milestones.

Each decision should be captured in an Architecture Decision Record before implementation.
