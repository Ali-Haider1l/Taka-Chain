# Taka Chain

**Taka Chain** is an independent, EVM-compatible Layer-1 blockchain project with native coin **TAKA**.

> Status: active engineering scaffold. This repository does not yet contain a Taka-specific node binary or a running network. No public testnet endpoint, genesis, audited client, live explorer, or tradable TAKA asset is being claimed.

## Core decisions

| Item | Decision |
|---|---|
| Network | Independent Layer 1 |
| Consensus | CometBFT Proof of Stake (target) |
| Application | Cosmos SDK + Cosmos EVM (integration pending) |
| Native asset | TAKA |
| Maximum supply | **21,000,000 TAKA** |
| Decimals | 18 |
| Base denomination | ataka |
| Smart contracts | Solidity / EVM |
| EVM wallets | MetaMask / Rabby |
| Native staking | Cosmos SDK staking module |

## Repository map

- [Architecture](docs/ARCHITECTURE.md)
- [Tokenomics](docs/TOKENOMICS.md)
- [Validator operations](docs/VALIDATORS.md)
- [Explorer and wallet design](docs/EXPLORER-WALLET.md)
- [Public testnet readiness](docs/TESTNET.md)
- [Roadmap](docs/ROADMAP.md)
- [Implementation status](docs/IMPLEMENTATION_STATUS.md)
- `internal/supply` — standalone supply-cap arithmetic and tests; not yet consensus enforcement.
- `apps/portal` — browser-based EVM RPC explorer/wallet portal. It requires a running Taka RPC and finalized chain ID.
- `scripts/build-evm-reference.sh` — builds the upstream Cosmos EVM example binary for engineering evaluation only; it is not a Taka node.

## Run current Go checks

Requires Go 1.25 or newer:

```sh
go test ./...
go vet ./...
```

## Portal

Open `apps/portal/index.html` in a modern browser after a Taka EVM JSON-RPC endpoint and chain ID have been published. The portal can read the latest block, look up a transaction, connect MetaMask/Rabby, add a configured network, display a native balance, and submit a wallet-signed native transfer. Do not use it with an untrusted RPC endpoint.

## Important

The standalone supply helper is not consensus enforcement. The Taka-specific app, node binary, genesis, unique chain IDs, multi-validator testnet, public RPC, Blockscout deployment, native staking UI, and security audit remain incomplete. No mainnet or public testnet is live.

Never enter seed phrases or private keys into the portal. Never publish validator keys, wallet recovery phrases, RPC credentials, or production secrets. Do not send real funds to any purported TAKA network until launch details are independently verified.


## Taka node build (development)

The repository now includes a reproducible build script that checks out Cosmos EVM v0.7.4, applies Taka-specific app identity/native-denom/genesis patches, adds a deterministic 21M TAKA outstanding-supply guard, and builds the `takad` binary.

```sh
TAKA_EVM_CHAIN_ID=262145 ./scripts/build-taka-node.sh
./scripts/init-local-taka-devnet.sh
.work/bin/takad start --home "$HOME/.taka-local"
```

The EVM chain ID shown is development-only. The local network is a single validator with valueless test funds. See [Node build guide](docs/NODE-BUILD.md). A successful build is not a public testnet or audited mainnet release.
