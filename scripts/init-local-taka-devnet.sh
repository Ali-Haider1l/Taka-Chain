#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="${ROOT}/.work/bin/takad"
HOME_DIR="${TAKA_HOME:-${HOME}/.taka-local}"
CHAIN_ID="${TAKA_CHAIN_ID:-taka-local-1}"
MONIKER="${TAKA_MONIKER:-taka-local-validator}"

[[ -x "$BIN" ]] || { echo "Build takad first" >&2; exit 1; }
[[ ! -e "$HOME_DIR/config/genesis.json" ]] || { echo "Refusing to overwrite existing home: $HOME_DIR" >&2; exit 1; }
command -v python3 >/dev/null || { echo "Python 3 is required" >&2; exit 1; }

"$BIN" init "$MONIKER" --chain-id "$CHAIN_ID" --home "$HOME_DIR"

# The test keyring is deliberately local-only. Capture and delete the JSON
# output so the generated mnemonic is never printed to the terminal/log.
KEY_JSON="$(mktemp)"
trap 'rm -f "$KEY_JSON"' EXIT
"$BIN" keys add validator --keyring-backend test --home "$HOME_DIR" --output json > "$KEY_JSON"
ADDRESS="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["address"])' "$KEY_JSON")"

# Cosmos EVM requires native-denom metadata. The devnet also uses zero
# inflation and CometBFT's app-side mempool, which is required by this
# Cosmos EVM version. JSON-RPC is enabled on loopback for smoke testing.
python3 - "$HOME_DIR/config/genesis.json" "$HOME_DIR/config/config.toml" "$HOME_DIR/config/app.toml" <<'PY'
import json
import re
import sys

genesis_path, comet_config_path, app_config_path = sys.argv[1:]
with open(genesis_path) as f:
    genesis = json.load(f)

bank = genesis["app_state"]["bank"]
bank["denom_metadata"] = [{
    "description": "Native Taka Chain asset",
    "denom_units": [
        {"denom": "ataka", "exponent": 0, "aliases": []},
        {"denom": "TAKA", "exponent": 18, "aliases": []},
    ],
    "base": "ataka",
    "display": "TAKA",
    "name": "Taka",
    "symbol": "TAKA",
}]

mint = genesis["app_state"]["mint"]
mint["minter"]["inflation"] = "0"
mint["minter"]["annual_provisions"] = "0"
for field in ("inflation_rate_change", "inflation_max", "inflation_min"):
    mint["params"][field] = "0"

with open(genesis_path, "w") as f:
    json.dump(genesis, f, indent=2)
    f.write("\n")

with open(comet_config_path) as f:
    config = f.read()
config, count = re.subn(r'(?m)^type = "flood"$', 'type = "app"', config, count=1)
if count != 1:
    raise SystemExit("Could not set CometBFT mempool.type=app")
with open(comet_config_path, "w") as f:
    f.write(config)

with open(app_config_path) as f:
    app_config = f.read()
start = app_config.index("[json-rpc]")
end = app_config.find("\n[", start + 1)
if end < 0:
    end = len(app_config)
section = app_config[start:end]
section, count = re.subn(r'(?m)^enable = false$', 'enable = true', section, count=1)
if count != 1:
    raise SystemExit("Could not enable local EVM JSON-RPC")
app_config = app_config[:start] + section + app_config[end:]
with open(app_config_path, "w") as f:
    f.write(app_config)
PY

"$BIN" genesis add-genesis-account "$ADDRESS" 1000000000000000000000000ataka --home "$HOME_DIR"
"$BIN" genesis gentx validator 100000000000000000000000ataka --chain-id "$CHAIN_ID" --keyring-backend test --home "$HOME_DIR"
"$BIN" genesis collect-gentxs --home "$HOME_DIR"
"$BIN" genesis validate --home "$HOME_DIR"

echo "Local single-validator devnet initialized; local test funds have no monetary value."
echo "Start: $BIN start --chain-id $CHAIN_ID --home $HOME_DIR"
