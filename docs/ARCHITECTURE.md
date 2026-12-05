# Architecture (proposed)

## Goal

Build an independent Layer-1 network with Ethereum Virtual Machine compatibility so Solidity contracts and common EVM developer tools can be used. TAKA is intended to be the native gas and staking asset.

## Components

1. **Consensus and validator layer** — Proof of Stake is the target. Select a maintained, production-grade consensus/client stack after a technical comparison. Define validator admission, staking, slashing, unbonding, finality, upgrades, and emergency recovery.
2. **Execution layer** — EVM execution, transaction pool, account state, gas accounting, logs, and JSON-RPC.
3. **Genesis and chain configuration** — unique chain ID, genesis allocations, fork schedule, gas parameters, bootnodes, and trusted checkpoint policy. Values must be generated and tested, not guessed.
4. **Node operations** — reproducible builds, signed releases, metrics, logs, backups, peer diversity, and documented upgrade procedures.
5. **Ecosystem** — explorer/indexer, wallet configuration, testnet-only faucets, Solidity templates, SDK examples, and eventually audited bridges/DEX infrastructure.

## Security boundaries

- Do not create a custom consensus algorithm for the first release.
- Do not launch with a single operator controlling all validators.
- Do not expose validator signing keys to web services or source control.
- Use hardware-backed or isolated key custody for production validators.
- Require independent audits and a public testnet before mainnet.
- Bridges are out of scope for the initial network; cross-chain bridges materially expand the attack surface.

## Decisions still open

- Execution/consensus client stack and version policy.
- Consensus protocol and validator governance.
- Chain ID and network identifiers.
- Genesis distribution and bounded staking reward reserve.
- Fee split, burn policy, block time, gas limit, and finality targets.
- Upgrade governance, emergency pause/recovery authority, and decentralization milestones.

Each decision should be captured in an Architecture Decision Record before implementation.
