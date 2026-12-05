# TAKA tokenomics

## Fixed parameters

| Parameter | Decision |
|---|---:|
| Asset | TAKA |
| Role | Native Layer-1 gas and staking asset |
| Maximum supply | 21,000,000 TAKA |
| Decimals | 18 |
| Base denomination | ataka |
| Conversion | 1 TAKA = 1,000,000,000,000,000,000 ataka |
| Inflation | No uncapped or automatic inflation |
| Token standard | Native Cosmos SDK bank asset with EVM account compatibility; not an Ethereum ERC-20 |

## Supply policy

21,000,000 TAKA is a hard ceiling, not a promise that all units are immediately circulating. The consensus application must reject any state transition that would make total outstanding supply exceed the cap. Burns reduce outstanding supply. Whether burned units can ever be reissued must be explicitly fixed in the chain rules; recommended default is that the cap measures cumulative issuance, so burned units do not silently create new mint authority.

The existing Go package in `internal/supply` is arithmetic scaffolding only. It is not yet connected to the chain's bank, mint, genesis, distribution or upgrade keepers and therefore does not enforce this cap on a running network.

## Allocation status

No allocation percentages are approved. Do not treat illustrative numbers, team allocations, investor allocations, airdrops, validator rewards or treasury balances as real commitments. Before genesis, publish:
- allocation categories and exact amounts;
- beneficiary/treasury addresses and proof of control;
- vesting cliffs, linear vesting and lockup rules;
- validator reward reserve and its maximum lifetime issuance;
- community distribution eligibility and anti-sybil rules;
- treasury governance and multisig policy;
- circulating-supply calculation and independent reconciliation.

The allocation table must sum to no more than 21,000,000 TAKA. Genesis balances plus all future mint authority must remain within the cap.

## Validator rewards

Proof of Stake requires incentives, but the network must not promise unlimited inflation. Candidate models for governance review:
1. A finite validator reward reserve carved out of the 21M cap and distributed under deterministic emission limits.
2. Transaction-fee revenue, subject to an explicit distribution/burn policy.
3. A disclosed combination of both.

No reward rate, APR, validator commission, or guaranteed return is specified. Actual yield depends on bonded stake, uptime, fees and governance-approved parameters. Staking involves slashing and unbonding risk.

## Fees and burns

Native TAKA is intended to pay transaction fees. The exact base fee, minimum gas price, priority fee handling, validator/proposer share, community pool share and burn percentage remain launch parameters. A burn is not a yield promise and does not guarantee price appreciation.

## Non-promises

TAKA has no guaranteed market price, exchange listing, liquidity, profit, or return. Testnet TAKA is valueless and must never be sold or represented as mainnet assets.
