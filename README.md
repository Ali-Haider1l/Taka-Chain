# Taka Chain

**Taka Chain** is an independent, EVM-compatible Layer-1 blockchain project with native coin **TAKA**.

> Status: early engineering scaffold. This repository is not yet a functioning blockchain network. No public network, deployed genesis, audited client, explorer, wallet, or tradable TAKA asset is being claimed.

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
| Consensus | Proof of Stake is the target; implementation stack remains under review |

## Repository contents

- [Tokenomics](docs/TOKENOMICS.md) — 21 million maximum supply and allocation rules.
- [Architecture](docs/ARCHITECTURE.md) — proposed EVM Layer-1 design.
- [Roadmap](docs/ROADMAP.md) — development stages.
- [ADR 0001](docs/decisions/0001-evm-stack.md) — proposed Cosmos EVM technology direction.
- [Implementation status](docs/IMPLEMENTATION_STATUS.md) — what is and is not implemented.
- `internal/supply` — initial Go supply-cap arithmetic and unit tests. This library is not yet wired into a blockchain's consensus or minting path.

## Run current checks

Requires Go 1.25 or newer:

```sh
go test ./...
go vet ./...
```

## Supply

TAKA has a fixed maximum supply of 21 million. Allocation, vesting, validator reward reserve, fee policy, and genesis distribution remain TBD. See [Tokenomics](docs/TOKENOMICS.md).

## Important status and safety

The Go supply package is an initial tested building block, not consensus enforcement. The chain app, native mint/bank integration, genesis validation, validator network, RPC endpoints, explorer, and wallet are not yet implemented. Do not use real funds or advertise a mainnet until the implementation is complete, independently audited, and operationally reviewed.

Never publish private keys, validator keys, seed phrases, RPC credentials, or production secrets. Chain IDs, genesis allocations, RPC endpoints, explorer URLs, and launch dates must not be invented or advertised before configured and verified.

## Contributing

See the design documents in `docs/`. Implementation choices should be recorded in architecture decision records before production deployment.
