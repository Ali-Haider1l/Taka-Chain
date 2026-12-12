#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="${ROOT}/.work/bin/takad"
HOME_DIR="${TAKA_TESTNET_HOME:-${ROOT}/.work/taka-four-validator}"
CHAIN_ID="${TAKA_TESTNET_CHAIN_ID:-taka-devnet-4}"
VALIDATORS=4

usage() { echo "Usage: $0 [up|status|stop|reset]"; }
command_name="${1:-up}"
case "$command_name" in
  up|status|stop|reset) ;;
  -h|--help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

if [[ "$command_name" == reset ]]; then
  "$0" stop || true
  rm -rf "$HOME_DIR"
  echo "Removed local development testnet: $HOME_DIR"
  exit 0
fi

if [[ "$command_name" == stop ]]; then
  for i in 0 1 2 3; do
    pid_file="$HOME_DIR/node$i.pid"
    if [[ -f "$pid_file" ]]; then
      pid="$(cat "$pid_file")"
      kill "$pid" 2>/dev/null || true
      rm -f "$pid_file"
    fi
  done
  echo "Stop signal sent to local TAKA validators."
  exit 0
fi

if [[ "$command_name" == status ]]; then
  python3 - "$CHAIN_ID" <<'PY'
import json, sys, urllib.request
chain = sys.argv[1]
for i in range(4):
    port = 26657 + i
    try:
        with urllib.request.urlopen(f"http://127.0.0.1:{port}/status", timeout=2) as r:
            s = json.load(r)["result"]
        print(f"validator{i}: chain={s['node_info']['network']} height={s['sync_info']['latest_block_height']} catching_up={s['sync_info']['catching_up']}")
    except Exception as e:
        print(f"validator{i}: unavailable ({e})")
PY
  exit 0
fi

[[ -x "$BIN" ]] || { echo "Build takad first: scripts/build-taka-node.sh" >&2; exit 1; }
command -v python3 >/dev/null || { echo "Python 3 is required" >&2; exit 1; }
mkdir -p "$(dirname "$HOME_DIR")"

if [[ ! -f "$HOME_DIR/validator0/takad/config/genesis.json" ]]; then
  mkdir -p "$HOME_DIR"
  "$BIN" testnet init-files \
    --chain-id "$CHAIN_ID" \
    --validator-count "$VALIDATORS" \
    --keyring-backend test \
    --node-daemon-home takad \
    --node-dir-prefix validator \
    --single-host \
    --output-dir "$HOME_DIR"

  # init-files creates four independent validator keys, four gentxs, a common
  # genesis, and local peer/port settings. Apply TAKA-specific settings to all.
  python3 - "$HOME_DIR" <<'PY'
import glob, json, os, re, sys
root = sys.argv[1]
metadata = [
    {"description":"Native Taka Chain asset", "denom_units":[{"denom":"ataka","exponent":0,"aliases":[]},{"denom":"TAKA","exponent":18,"aliases":[]}], "base":"ataka", "display":"TAKA", "name":"Taka", "symbol":"TAKA"},
    {"description":"TAKA EVM test denomination", "denom_units":[{"denom":"atest","exponent":0,"aliases":[]},{"denom":"tTAKA","exponent":18,"aliases":[]}], "base":"atest", "display":"tTAKA", "name":"Taka Test", "symbol":"tTAKA"},
]
for path in sorted(glob.glob(os.path.join(root, "validator*", "takad", "config", "genesis.json"))):
    with open(path) as f: genesis = json.load(f)
    genesis["app_state"]["bank"]["denom_metadata"] = metadata
    mint = genesis["app_state"]["mint"]
    mint["minter"]["inflation"] = "0"
    mint["minter"]["annual_provisions"] = "0"
    for key in ("inflation_rate_change", "inflation_max", "inflation_min"):
        mint["params"][key] = "0"
    with open(path, "w") as f:
        json.dump(genesis, f, indent=2); f.write("\n")
for path in sorted(glob.glob(os.path.join(root, "validator*", "takad", "config", "config.toml"))):
    with open(path) as f: config = f.read()
    config, count = re.subn(r'(?m)^type = "flood"$', 'type = "app"', config, count=1)
    if count != 1: raise SystemExit(f"Could not set app mempool in {path}")
    for section_name, next_section in (("rpc", "p2p"), ("p2p", "mempool")):
        start = config.index(f"[{section_name}]")
        end = config.find(f"\n[{next_section}]", start + 1)
        if end < 0: end = len(config)
        section = config[start:end].replace("tcp://0.0.0.0:", "tcp://127.0.0.1:")
        config = config[:start] + section + config[end:]
    with open(path, "w") as f: f.write(config)
for path in sorted(glob.glob(os.path.join(root, "validator*", "takad", "config", "app.toml"))):
    with open(path) as f: app = f.read()
    app = app.replace('address = "tcp://0.0.0.0:', 'address = "tcp://127.0.0.1:')
    app = app.replace('address = "0.0.0.0:', 'address = "127.0.0.1:')
    with open(path, "w") as f: f.write(app)
PY
fi

# Refuse to start a second process for a validator that is already running.
for i in 0 1 2 3; do
  pid_file="$HOME_DIR/node$i.pid"
  if [[ -f "$pid_file" ]] && kill -0 "$(cat "$pid_file")" 2>/dev/null; then
    continue
  fi
  rm -f "$pid_file"
  node_home="$HOME_DIR/validator$i/takad"
  [[ -f "$node_home/config/genesis.json" ]] || { echo "Missing validator home: $node_home" >&2; exit 1; }
  nohup "$BIN" start --chain-id "$CHAIN_ID" --home "$node_home" > "$HOME_DIR/validator$i.log" 2>&1 < /dev/null &
  echo "$!" > "$pid_file"
done

python3 - "$CHAIN_ID" <<'PY'
import json, sys, time, urllib.request
chain = sys.argv[1]
def get(url):
    with urllib.request.urlopen(url, timeout=3) as r: return json.load(r)
last = {}
for _ in range(90):
    ready = True
    for i in range(4):
        try:
            s = get(f"http://127.0.0.1:{26657+i}/status")["result"]
            height = int(s["sync_info"]["latest_block_height"])
            if s["node_info"]["network"] != chain or height < 2 or s["sync_info"]["catching_up"]:
                ready = False
            last[i] = (height, s["sync_info"]["catching_up"])
            req = urllib.request.Request(
                f"http://127.0.0.1:{8545+10*i}",
                data=json.dumps({"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}).encode(),
                headers={"Content-Type":"application/json"})
            with urllib.request.urlopen(req, timeout=3) as r: evm_chain = json.load(r).get("result")
            if evm_chain != "0x40001": ready = False
        except Exception:
            ready = False
    if ready: break
    time.sleep(1)
else:
    raise SystemExit(f"Four-validator testnet did not become ready: {last}")
for i in range(4):
    print(f"validator{i}: height={last[i][0]} EVM chain ID=0x40001")
validators = get("http://127.0.0.1:26657/validators")["result"]
if int(validators.get("total", 0)) != 4:
    raise SystemExit(f"Expected 4 active validators, got {validators.get('total')}")
print("Active validator set:", validators["total"])
PY

echo "Four-validator TAKA development testnet is running."
echo "Home: $HOME_DIR"
echo "Stop: $0 stop"
echo "Reset (deletes this local testnet): $0 reset"
