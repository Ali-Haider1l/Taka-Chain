#!/usr/bin/env bash
set -euo pipefail

# Builds the pinned upstream Cosmos EVM example binary for local engineering
# evaluation only. This does NOT build a Taka Chain node and must never be
# advertised as a Taka testnet or mainnet binary.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="${ROOT}/.work/cosmos-evm"
TAG="v0.7.4"

if ! command -v git >/dev/null 2>&1 || ! command -v go >/dev/null 2>&1; then
  echo "git and Go are required" >&2
  exit 1
fi

mkdir -p "$(dirname "$WORK")"
if [[ ! -d "$WORK/.git" ]]; then
  git clone --filter=blob:none --branch "$TAG" --depth 1 https://github.com/cosmos/evm.git "$WORK"
else
  git -C "$WORK" fetch --tags --depth 1 origin "$TAG"
  git -C "$WORK" checkout --detach "$TAG"
fi

actual="$(git -C "$WORK" describe --tags --exact-match)"
if [[ "$actual" != "$TAG" ]]; then
  echo "Unexpected Cosmos EVM revision: $actual" >&2
  exit 1
fi

echo "Building upstream evmd reference binary (NOT Taka Chain)..."
make -C "$WORK" build
install -Dm755 "$WORK/build/evmd" "$ROOT/.work/bin/evmd-reference"
echo "Built: $ROOT/.work/bin/evmd-reference"
echo "This binary uses upstream example-chain identity and configuration."
