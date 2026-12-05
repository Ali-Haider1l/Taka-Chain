# Taka Chain

**Taka Chain** is an independent, EVM-compatible Layer-1 blockchain project with native coin **TAKA**.

> Status: early specification / development stage. No public network, deployed genesis, audited client, explorer, wallet, or tradable TAKA asset is being claimed.

## Core decisions

| Item | Decision |
|---|---|
| Network | Independent Layer 1 |
| Execution | EVM-compatible |
| Native asset | TAKA |
| Maximum supply | **21,000,000 TAKA** |
| Base units | 1 TAKA = 10^18 base units |
| Supply policy | Hard cap; no issuance above the cap |
| Smart contracts | Solidity / EVM |
| Wallet compatibility | EVM wallets, subject to final chain configuration |
| Consensus | Proof of Stake is the target; implementation is not yet selected |

## Supply

TAKA has a fixed maximum supply of 21 million. Allocation, vesting, validator reward reserve, fee policy, and genesis distribution remain TBD. See [Tokenomics](docs/TOKENOMICS.md).

## Development status

This repository currently contains the project specification and implementation plan. It is not yet a functioning blockchain. See [Architecture](docs/ARCHITECTURE.md) and [Roadmap](docs/ROADMAP.md).

## Safety and launch policy

- Development must begin on a local devnet and then a public testnet.
- Never use real funds or advertise a mainnet until independent security reviews, operational monitoring, validator diversity, recovery procedures, and a public launch checklist are complete.
- Never publish private keys, validator keys, seed phrases, RPC credentials, or production secrets.
- Chain ID, genesis, RPC endpoints, explorer URLs, token allocations, and launch dates must not be invented or advertised before actually configured and verified.

## Contributing

See the design documents in `docs/`. Implementation choices should be recorded in architecture decision records before production deployment.
