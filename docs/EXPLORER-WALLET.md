# Explorer and wallet integration

## Explorer

Use Blockscout as the EVM explorer. It should connect to Taka's public Ethereum JSON-RPC and index the chain's actual chain ID. Configure the indexer, API and web UI with production secrets stored outside the repository.

Required public pages:
- latest blocks and transactions;
- transaction receipt/status and gas;
- account balances and token transfers;
- contract pages, verified source and read/write contract UI;
- validator/staking links to the native Cosmos explorer/API where available;
- network status and chain metadata.

Blockscout is not live until it has indexed a running Taka network and its displayed heights, hashes, balances and receipts have been reconciled against independent RPC nodes.

## EVM wallet configuration

MetaMask and Rabby can connect through the chain's Ethereum JSON-RPC. The final network configuration must publish:
- network name: Taka Chain;
- unique EVM chain ID (not selected yet);
- HTTPS RPC URL and WebSocket URL;
- native currency symbol: TAKA;
- explorer URL;
- address and transaction links.

Do not use localhost endpoints or the Cosmos EVM example chain's chain ID in public wallet instructions.

## Native staking

EVM wallets are suitable for EVM transfers and Solidity applications. Native staking operations use the Cosmos staking module. Unless a reviewed and tested staking precompile is implemented, staking requires a Cosmos-compatible wallet and the chain's native REST/gRPC endpoints. Do not claim that a MetaMask button can delegate or unbond until that transaction path exists and is tested.

## Security

Never ask users for seed phrases or private keys. Wallet connection must request public account access only. Transaction signing must remain in the user's wallet. A web wallet must not collect or transmit secret recovery phrases.
