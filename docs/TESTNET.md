# Public testnet readiness and deployment

## Current status

There is no public Taka testnet endpoint, genesis file, faucet, validator set, chain ID or explorer deployment in this repository yet. Do not send funds to anyone claiming otherwise. Testnet TAKA will have no monetary value.

## Prerequisites before announcing a testnet

1. Integrate a Taka-specific Cosmos SDK + Cosmos EVM application; do not deploy the upstream `evmd` sample as if it were Taka.
2. Finalize a unique Cosmos chain ID and EVM chain ID.
3. Implement and test consensus-level supply enforcement.
4. Generate a reproducible genesis file with a published SHA-256 checksum and a transparent test allocation.
5. Operate multiple independently hosted validators and sentry nodes.
6. Publish HTTPS RPC, WebSocket, REST/gRPC and peer seeds.
7. Deploy Blockscout and verify indexed data against RPC.
8. Publish wallet network settings, faucet policy, reset policy and support/incident channels.
9. Test validator outages, restarts, state sync, snapshots, upgrades and chain halt/recovery.
10. Publish testnet terms and explicitly state that testnet tokens have no value.

## Endpoint publication template

Fill these values only after the services exist and have been externally checked:

| Service | Public endpoint |
|---|---|
| Cosmos RPC | TBD |
| Cosmos REST | TBD |
| Cosmos gRPC | TBD |
| EVM JSON-RPC | TBD |
| EVM WebSocket | TBD |
| P2P seeds | TBD |
| Blockscout | TBD |
| Faucet | TBD |
| Cosmos chain ID | TBD |
| EVM chain ID | TBD |
| Genesis SHA-256 | TBD |

## Go-live checklist

- [ ] Taka-specific node binary builds reproducibly from a clean checkout.
- [ ] Genesis initializes and all validators agree on app hash and block height.
- [ ] At least four independent validator operators participate.
- [ ] Restart and state-sync tests pass.
- [ ] EVM transfers and Solidity deployment work through public RPC.
- [ ] Native delegation, undelegation, rewards and slashing tests pass.
- [ ] Hard cap is enforced in actual application state transitions.
- [ ] Blockscout is synchronized and independently reconciled.
- [ ] Wallet configuration is tested on MetaMask/Rabby and a Cosmos wallet.
- [ ] Security review and incident response plan are published.
