# Implementation status

This repository now includes an initial, tested Go package for the TAKA hard-supply invariant and CI checks. It is **not yet a functioning blockchain node**. The supply package is not yet connected to a Cosmos SDK bank/mint keeper or genesis validation, so it must not be treated as consensus enforcement until that integration and its integration tests exist.

## Implemented in this repository

- 21,000,000 TAKA maximum expressed in 18-decimal base units.
- Pure Go validation for mint transitions, including negative, nil, and over-cap inputs.
- Unit tests and GitHub Actions CI for formatting, vetting, and Go tests.

## Still required for a real Taka devnet

- Create a chain application that integrates a pinned, supported Cosmos SDK / Cosmos EVM / CometBFT release family.
- Wire supply enforcement into every mint path, genesis import/export, governance action, and upgrade handler; prevent bypass through module accounts or bank sends.
- Configure a unique EVM chain ID, Cosmos chain ID, native denom and genesis; publish allocations only after they are approved.
- Build and run multiple validators, test P2P, consensus, restart/recovery, RPC, and wallet transactions.
- Add explorer/indexer, public testnet faucet, monitoring, validator operations, and independent audits.

Do not use real funds on a development network. Do not advertise a mainnet or token listing before it exists and has passed independent review.
