# ADR 0001: Initial EVM Layer-1 technology direction

- Status: Proposed, not yet approved for production
- Date: 2026-12-05

## Context

Taka Chain is intended to be an independent Layer-1 with TAKA as its native gas/staking asset, a hard maximum supply of 21,000,000 TAKA, Solidity support, and Ethereum-style JSON-RPC/wallet compatibility.

A standalone Ethereum execution client is not a complete PoS chain by itself. For example, Geth is an execution client and requires a compatible consensus client to follow a PoS network. See the official Geth consensus-client documentation: https://geth.ethereum.org/docs/getting-started/consensus-clients.

## Proposed direction

Evaluate **Cosmos SDK + Cosmos EVM + CometBFT** as the first implementation stack. Cosmos EVM documents Solidity execution, Ethereum JSON-RPC, EVM wallet compatibility, and configurable chain modules. CometBFT supplies the consensus engine.

Upstream maturity is a material risk: the Cosmos EVM repository currently states that it is issuing v0.x releases while audit, testing, and stability work continue. Therefore, do not treat it as production-ready by default. Pin an exact release/commit, review its security status and upgrade path, run upstream tests, and perform an independent security review before public testnet or mainnet.

References:
- https://github.com/cosmos/evm
- https://cosmos.network/technology
- https://geth.ethereum.org/docs/getting-started/consensus-clients

## Consequences

- Native TAKA must be the chain's configured EVM gas denomination; it must not be represented as an ERC-20 on another chain.
- The implementation must enforce the 21,000,000 TAKA cap across genesis and all subsequent issuance.
- EVM chain ID, Cosmos chain ID, denomination, genesis allocation, validator rules, staking reward reserve, fee policy, and upgrade governance remain unset until tested and reviewed.
- No production network, token distribution, public RPC, or launch date is authorized by this proposal.

## Alternatives to compare

1. A Geth-based custom PoS network paired with a suitable consensus client. This requires careful design of consensus integration and genesis; Geth alone is insufficient for PoS.
2. Other maintained EVM Layer-1 frameworks with a transparent maintenance and audit record.

## Acceptance criteria before implementation

- Written comparison of maintenance status, security audits, client diversity, upgrade process, EVM compatibility, validator operations, and resource requirements.
- Reproducible local multi-validator devnet.
- Automated tests proving total native TAKA supply cannot exceed 21,000,000 × 10^18 base units.
- Independent review before any public testnet handling user assets.
