package supply

import (
	"errors"
	"math/big"
	"testing"
)

func TestBaseUnits(t *testing.T) {
	got, err := BaseUnits(21_000_000)
	if err != nil {
		t.Fatal(err)
	}
	if got.Cmp(MaxSupplyBaseUnits()) != 0 {
		t.Fatalf("got %s", got)
	}
}

func TestValidateTransition(t *testing.T) {
	cap := MaxSupplyBaseUnits()
	one := big.NewInt(1)
	cases := []struct {
		name           string
		current, mint  *big.Int
		want           error
	}{
		{"mint within cap", new(big.Int).Sub(new(big.Int).Set(cap), one), one, nil},
		{"mint over cap", new(big.Int).Set(cap), one, ErrSupplyCapExceeded},
		{"negative mint", big.NewInt(0), big.NewInt(-1), ErrInvalidSupply},
		{"nil supply", nil, one, ErrInvalidSupply},
		{"already over cap", new(big.Int).Add(new(big.Int).Set(cap), one), big.NewInt(0), ErrInvalidSupply},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			err := ValidateTransition(tc.current, tc.mint)
			if !errors.Is(err, tc.want) {
				t.Fatalf("got %v, want %v", err, tc.want)
			}
		})
	}
}

func TestInputsAreNotMutated(t *testing.T) {
	current := big.NewInt(10)
	mint := big.NewInt(5)
	if err := ValidateTransition(current, mint); err != nil {
		t.Fatal(err)
	}
	if current.Int64() != 10 || mint.Int64() != 5 {
		t.Fatal("input values were mutated")
	}
}
