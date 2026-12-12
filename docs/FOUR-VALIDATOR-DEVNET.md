# Four-validator local TAKA testnet

This creates a **private, single-machine development network** with four independent validator homes. It is useful for testing genesis, validator-set formation, CometBFT peer communication, block production, and the EVM JSON-RPC interface. It is not a public testnet or mainnet.

## Requirements

- Linux x86-64 development node built with `scripts/build-taka-node.sh`
- Python 3
- Local ports available: CometBFT RPC 26657–26660, P2P 16656–16659, EVM JSON-RPC 8545/8555/8565/8575, plus the generated local API/gRPC ports

## Start

```sh
bash scripts/build-taka-node.sh
bash scripts/local-four-validator-testnet.sh up
```

The script uses the node's `testnet init-files` command to generate four separate validator keys and gentxs, then applies TAKA's native-denom metadata, disables inflation in this development genesis, switches CometBFT to the app-side mempool, and binds RPC/API services to loopback. It waits until all four validators are producing/observing blocks and each EVM endpoint reports chain ID `0x40001`.

Default data directory: `.work/taka-four-validator`. Override it with `TAKA_TESTNET_HOME`. Override the development Cosmos chain ID with `TAKA_TESTNET_CHAIN_ID`.

## Operations

```sh
bash scripts/local-four-validator-testnet.sh status
bash scripts/local-four-validator-testnet.sh stop
bash scripts/local-four-validator-testnet.sh reset
```

`reset` deletes the selected local testnet directory. The generated test keys and test balances are disposable and have no monetary value. Do not reuse these keys or this setup for real funds.

## Network endpoints

| Validator | CometBFT RPC | EVM JSON-RPC |
|---|---:|---:|
| validator0 | 26657 | 8545 |
| validator1 | 26658 | 8555 |
| validator2 | 26659 | 8565 |
| validator3 | 26660 | 8575 |

All RPC endpoints are intended for local development only and bind to loopback.
