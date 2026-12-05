#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="${ROOT}/.work/bin/takad"
HOME_DIR="${TAKA_HOME:-${HOME}/.taka-local}"
CHAIN_ID="${TAKA_CHAIN_ID:-taka-local-1}"
MONIKER="${TAKA_MONIKER:-taka-local-validator}"
[[ -x "$BIN" ]] || { echo "Build takad first" >&2; exit 1; }
[[ ! -e "$HOME_DIR/config/genesis.json" ]] || { echo "Refusing to overwrite existing home: $HOME_DIR" >&2; exit 1; }
"$BIN" init "$MONIKER" --chain-id "$CHAIN_ID" --home "$HOME_DIR"
"$BIN" keys add validator --keyring-backend test --home "$HOME_DIR"
ADDRESS="$("$BIN" keys show validator -a --keyring-backend test --home "$HOME_DIR")"
"$BIN" genesis add-genesis-account "$ADDRESS" 1000000000000000000000000ataka --home "$HOME_DIR"
"$BIN" genesis gentx validator 100000000000000000000000ataka --chain-id "$CHAIN_ID" --keyring-backend test --home "$HOME_DIR"
"$BIN" genesis collect-gentxs --home "$HOME_DIR"
echo "Local single-validator devnet initialized; local test funds have no monetary value."
echo "Start: $BIN start --home $HOME_DIR"
