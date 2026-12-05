# Validator operations

## Intended model

Taka Chain uses CometBFT proof of stake with native Cosmos SDK staking and slashing modules. Validators bond TAKA and sign consensus messages. Delegators delegate stake to validators and share protocol-defined rewards and slashing exposure.

## Parameters still requiring governance/security review

- minimum self-delegation;
- maximum validator set;
- unbonding duration;
- commission bounds and change rate;
- downtime jail duration and signed-block window;
- downtime and double-sign slash fractions;
- evidence age;
- distribution and community-pool policy;
- reward reserve schedule and fee distribution.

These are intentionally not assigned arbitrary production values.

## Operational requirements

- Run validator consensus keys on hardened hosts; use remote signers/HSMs where practical.
- Keep public RPC and P2P endpoints on sentry infrastructure.
- Restrict validator RPC to localhost/private networks.
- Back up node state and validator signing state securely; never duplicate an active consensus key across machines.
- Monitor missed blocks, peer count, disk, memory, RPC latency, jailed status and signing errors.
- Document key rotation, node replacement, state sync, snapshot restore and emergency halt procedures.
- Run at least four independent validators for public testnet; one machine with four processes is not independent decentralization.

## Operator commands

Exact binary commands and flags will be published only after the Taka-specific application and its CLI are built and pinned. The upstream `evmd` sample binary is not a Taka validator client.
