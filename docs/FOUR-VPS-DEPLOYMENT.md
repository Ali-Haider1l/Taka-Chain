# Four-VPS validator deployment (Ubuntu 24.04)

This is deployment automation scaffolding, not a public testnet launch. It does not create a valid public genesis, choose production chain parameters, configure a public RPC gateway, or make the current development binary production-ready.

## Current safety status

- The repository's node build is pinned to Cosmos EVM v0.7.4 and remains a development integration.
- The four-process local testnet is a smoke-test harness; four processes on one host are not four independent operators.
- The TAKA hard cap must be proven in the actual application state transitions, including genesis, bank, mint, staking rewards and upgrades, before public use.
- Do not accept deposits, sell testnet tokens, or advertise this network as mainnet.
- Do not reuse the local development chain ID or EVM chain ID for a public network.

## Server plan

Use four separately hosted Ubuntu 24.04 LTS VPS instances, preferably across at least two providers/regions and controlled by independent operators.

Recommended starting size per validator:
- 4 dedicated or high-performance vCPU;
- 8 GB RAM;
- 160 GB NVMe SSD (increase after measuring state growth);
- stable public IPv4 and private networking where available;
- provider snapshots/backups for node data, with validator signing state backed up separately and encrypted.

Consensus key custody must remain independent. Never copy one validator's priv_validator_key.json to another server. Do not put keys, mnemonics, passwords, or real IP inventory in Git.

## Required private files

Build the node from the pinned source and place the resulting executable at .work/bin/takad on the Ansible control machine.

Create a private inventory by copying deploy/ansible/inventory.example.yml to deploy/ansible/inventory.yml. Replace documentation IPs, chain ID, node IDs, and bundle paths. The real inventory is git-ignored.

Each host needs a separately prepared bundle outside Git:

~~~text
deploy/secrets/taka-validator-1/
  config/genesis.json
  config/config.toml
  config/app.toml
  config/priv_validator_key.json
  config/node_key.json
  data/priv_validator_state.json
~~~

Repeat for validators 2–4. All four bundles must contain the exact same genesis file (verify its SHA-256 independently). Each bundle must contain that validator's own unique consensus key, P2P node key, and signing-state file. Never share a validator signing key between machines.

## Genesis and peer configuration are a separate, gated task

Do not use the existing --single-host local testnet output as a public genesis without rewriting and independently reviewing every node's P2P configuration. Its local peer addresses and ports are intended for one-machine tests.

Before deployment:
1. Finalize and review the TAKA-specific Cosmos chain ID, EVM chain ID, denomination, genesis allocations, staking, slashing, unbonding, fee and upgrade parameters.
2. Generate the genesis with the exact pinned TAKA binary and publish its SHA-256.
3. Ensure genesis contains the four intended validator gentxs and that the consensus public keys match the operators' separately held private keys.
4. Give each node a unique node_key.json and consensus key. Set persistent_peers to the other validators as NODE_ID@PUBLIC_IP:26656 (or private IPs over a secured private network).
5. Set each node's P2P listener to accept peer traffic on its intended interface and port. Keep CometBFT RPC, REST, gRPC and EVM JSON-RPC bound to loopback/private interfaces only.
6. Compare the genesis checksum on all four hosts before starting any validator.

A safe ceremony should generate each operator's consensus key on that operator's own machine, exchange only public consensus keys, and assemble a reproducible genesis. If a temporary coordinator is used by the current CLI to assemble gentxs, treat it as a sensitive offline ceremony and securely destroy its temporary private-key material after each operator has verified custody. Do not upload any key bundle to GitHub Actions or a public artifact store.

## Deploy

Install Ansible on a trusted workstation. Install the community.general collection if you enable UFW management:

~~~bash
ansible-galaxy collection install community.general
cp deploy/ansible/inventory.example.yml deploy/ansible/inventory.yml
# Edit deploy/ansible/inventory.yml and prepare the private bundles.
ansible -i deploy/ansible/inventory.yml validators -m ping
ansible-playbook -i deploy/ansible/inventory.yml deploy/ansible/deploy-validators.yml --syntax-check
ansible-playbook -i deploy/ansible/inventory.yml deploy/ansible/deploy-validators.yml --check --diff
ansible-playbook -i deploy/ansible/inventory.yml deploy/ansible/deploy-validators.yml
~~~

The playbook installs the binary, creates a locked-down service account, copies only the selected host's bundle, installs a hardened systemd unit, and checks that CometBFT RPC is not bound to a public wildcard. UFW changes are opt-in (taka_manage_ufw: true); confirm the SSH port and out-of-band console access before enabling a firewall remotely.

## Network exposure

| Port | Purpose | Exposure |
|---|---|---|
| 26656/TCP | CometBFT P2P | Public or private peering |
| 26657/TCP | CometBFT RPC | Loopback/private only |
| 1317/TCP | Cosmos REST | Private; publish only through gateway |
| 9090/TCP | Cosmos gRPC | Private; publish only through gateway |
| 8545/TCP | EVM JSON-RPC | Private; publish only through gateway |
| 8546/TCP | EVM WebSocket | Private; publish only through gateway |

Do not expose validator RPC or EVM JSON-RPC directly. A separate RPC gateway tier still needs to be built and tested with TLS, per-IP and per-method rate limits, request/body limits, health checks, abuse monitoring, and upstream failover. Gateway hosts should be the only machines allowed to reach validator RPC over the private network. Do not publish a gateway endpoint until access controls have been externally tested.

## Post-deployment verification

From each validator, verify:
- systemctl is-active takad;
- takad status --home /var/lib/taka reports the expected chain ID and catching_up: false;
- peer count and persistent peers show the other three nodes;
- all four nodes report the same committed block height and app hash;
- validator set contains exactly the intended operators;
- a validator restart does not double-sign or reset signing state.

From an external network, verify only P2P is reachable on validator IPs. Confirm RPC, REST, gRPC and EVM ports are not reachable directly. Public RPC tests must target the separate gateway after it is implemented.

## Rollback

Stop the service with sudo systemctl stop takad. Preserve validator signing state and node data for investigation. Never restore a validator from an old copy of priv_validator_state.json while it may have signed newer blocks; this can cause double-signing. Coordinate recovery with the other operators and follow a reviewed consensus-key recovery procedure.
