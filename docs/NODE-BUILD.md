# Taka-specific node build

`scripts/build-taka-node.sh` checks out Cosmos EVM `v0.7.4`, applies fail-closed patches, and compiles `takad`. It sets the Taka app name, home directory, Bech32 prefix and native denomination; removes the upstream demo WEVMOS token pair; and requires an explicit EVM chain ID.

The application checks genesis supply and post-module EndBlock supply against 21,000,000 × 10^18 ataka. This enforces an outstanding-supply ceiling. A cumulative-issuance cap that never restores burned units requires a separate consensus counter and migration.

Build requirements: Git, Python 3, Make, CGO toolchain and Go 1.25.9.

```sh
TAKA_EVM_CHAIN_ID=262145 ./scripts/build-taka-node.sh
```

262145 is a CI/local compile value only, not a selected public chain ID. Public EVM and Cosmos chain IDs must be collision-checked before testnet.

Local one-validator development network:

```sh
./scripts/init-local-taka-devnet.sh
.work/bin/takad start --home "$HOME/.taka-local"
```

This is not a public testnet. Run multi-validator, genesis, supply-cap, EVM, staking, slashing, restart, state-sync, upgrade and security tests before public launch.
