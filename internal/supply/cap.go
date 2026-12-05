// Package supply contains consensus-critical TAKA supply invariants.
// This package is a tested building block; it is not yet wired into a running chain app.
package supply

import (
	"errors"
	"math/big"
)

const Decimals = 18
const MaxSupplyTAKA = 21_000_000

var (
	ErrNegativeAmount    = errors.New("TAKA amount cannot be negative")
	ErrSupplyCapExceeded = errors.New("TAKA maximum supply exceeded")
	ErrInvalidSupply     = errors.New("invalid TAKA supply values")
	baseUnit             = new(big.Int).Exp(big.NewInt(10), big.NewInt(Decimals), nil)
	maxSupply            = new(big.Int).Mul(big.NewInt(MaxSupplyTAKA), baseUnit)
)

// BaseUnits returns the number of indivisible base units in whole TAKA.
func BaseUnits(taka int64) (*big.Int, error) {
	if taka < 0 {
		return nil, ErrNegativeAmount
	}
	return new(big.Int).Mul(big.NewInt(taka), baseUnit), nil
}

// MaxSupplyBaseUnits returns a copy of the hard cap in base units.
func MaxSupplyBaseUnits() *big.Int {
	return new(big.Int).Set(maxSupply)
}

// ValidateTransition checks that a proposed mint keeps total supply at or below
// 21 million TAKA. Inputs are base-unit integers and are never mutated.
func ValidateTransition(currentSupply, mintAmount *big.Int) error {
	if currentSupply == nil || mintAmount == nil || currentSupply.Sign() < 0 || mintAmount.Sign() < 0 {
		return ErrInvalidSupply
	}
	if currentSupply.Cmp(maxSupply) > 0 {
		return ErrInvalidSupply
	}
	if new(big.Int).Add(new(big.Int).Set(currentSupply), mintAmount).Cmp(maxSupply) > 0 {
		return ErrSupplyCapExceeded
	}
	return nil
}
