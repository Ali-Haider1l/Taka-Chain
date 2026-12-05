# TAKA Tokenomics

## Fixed supply

- Name: Taka
- Symbol: TAKA
- Maximum supply: **21,000,000 TAKA**
- Decimal precision: **18**
- Maximum base units: **21,000,000,000,000,000,000,000,000**
- Rule: the protocol must reject any issuance that would make cumulative TAKA supply exceed the cap.

The maximum supply is a ceiling, not a promise that all coins are minted or circulating at launch.

## Issuance and staking

A fixed cap means validator rewards cannot rely on unlimited inflation. The design must choose and document a bounded reward source before testnet economics are finalized. Candidate sources include:
1. a clearly disclosed genesis allocation reserved for validator rewards, released under a transparent schedule; and/or
2. a portion of transaction fees, if the final fee policy routes fees to validators.

No reward reserve, validator APR, burn rate, or annual issuance is set here. Those values require an explicit allocation and economic/security review. The chain must not silently mint beyond 21 million.

## Allocation

All allocation percentages and quantities are **TBD**. Before genesis, publish a complete table whose amounts sum to no more than 21,000,000 TAKA, including community/ecosystem, validator and security incentives, development, treasury, liquidity if any, and any founder or contributor allocation.

Every non-community allocation should have public vesting, lockup, multisig custody, and disclosure terms. Unallocated supply must remain unissued or be handled by a documented, auditable rule.

## Required invariants

- totalSupply must always be less than or equal to 21,000,000 × 10^18 base units.
- No admin key or governance proposal may bypass the cap.
- Genesis allocations plus all future issuance must fit within the cap.
- Burns reduce circulating and total supply; burned units must never be re-minted unless the protocol explicitly defines a compliant mechanism.
- Explorer and wallet displays must distinguish maximum, minted, and circulating supply.

## Important notice

This is a technical design decision, not an offer, promise of value, investment recommendation, or evidence that TAKA is currently issued, listed, or transferable.
