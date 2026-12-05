#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="${ROOT}/.work/cosmos-evm"
TAG="v0.7.4"
: "${TAKA_EVM_CHAIN_ID:?Set TAKA_EVM_CHAIN_ID to a reviewed numeric EVM chain ID}"
[[ "$TAKA_EVM_CHAIN_ID" =~ ^[1-9][0-9]{0,18}$ ]] || { echo "Invalid TAKA_EVM_CHAIN_ID" >&2; exit 1; }
command -v git >/dev/null; command -v go >/dev/null; command -v python3 >/dev/null
mkdir -p "$(dirname "$WORK")"
if [[ ! -d "$WORK/.git" ]]; then
 git clone --filter=blob:none --branch "$TAG" --depth 1 https://github.com/cosmos/evm.git "$WORK"
else
 git -C "$WORK" fetch --tags --depth 1 origin "$TAG"
 git -C "$WORK" checkout --detach "$TAG"
 git -C "$WORK" reset --hard "$TAG"
fi
[[ "$(git -C "$WORK" describe --tags --exact-match)" == "$TAG" ]]
python3 - "$WORK" "$TAKA_EVM_CHAIN_ID" <<'PY'
from pathlib import Path
import sys
root=Path(sys.argv[1]); chain_id=sys.argv[2]
def patch(rel, old, new, count=1):
 p=root/rel; s=p.read_text(); n=s.count(old)
 if n != count: raise SystemExit(f"Unsafe patch {rel}: expected {count}, found {n}: {old!r}")
 p.write_text(s.replace(old,new,count))
patch("evmd/app.go",'const appName = "evmd"','const appName = "taka"')
patch("evmd/app.go",'sdk.DefaultPowerReduction = utils.AttoPowerReduction','sdk.DefaultPowerReduction = utils.AttoPowerReduction\n\tsdk.DefaultBondDenom = "ataka"')
patch("evmd/config/config.go",'GetNodeHomeDirectory(".evmd")','GetNodeHomeDirectory(".taka")')
patch("evmd/config/bech32.go",'Bech32Prefix = "cosmos"','Bech32Prefix = "taka"')
patch("evmd/cmd/evmd/main.go",'svrcmd.Execute(rootCmd, "evmd", config.MustGetDefaultNodeHome())','svrcmd.Execute(rootCmd, "takad", config.MustGetDefaultNodeHome())')
patch("evmd/cmd/evmd/cmd/root.go",'Use:   "evmd",','Use:   "takad",')
patch("evmd/cmd/evmd/cmd/root.go",'Short: "exemplary Cosmos EVM app",','Short: "Taka Chain Layer-1 node",')
patch("x/vm/types/params.go",'DefaultEVMDenom = "uatom"','DefaultEVMDenom = "ataka"')
patch("x/vm/types/params.go",'DefaultEVMExtendedDenom = "aatom"','DefaultEVMExtendedDenom = "ataka"')
patch("x/vm/types/params.go",'DefaultEVMDisplayDenom = "atom"','DefaultEVMDisplayDenom = "TAKA"')
patch("x/vm/types/params.go",'DefaultEVMChainID uint64 = 262144',f'DefaultEVMChainID uint64 = {chain_id}')
p=root/"evmd/genesis.go"; s=p.read_text(); before=s
s=s.replace("import (\\n", "import (\\n\\tsdkmath \\"cosmossdk.io/math\\"\\n", 1)
s=s.replace('evmGenState.Params.ActiveStaticPrecompiles = evmtypes.AvailableStaticPrecompiles\n',
'''evmGenState.Params.ActiveStaticPrecompiles = evmtypes.AvailableStaticPrecompiles
	evmGenState.Params.EvmDenom = "ataka"
	evmGenState.Params.ExtendedDenomOptions = &evmtypes.ExtendedDenomOptions{ExtendedDenom: "ataka"}
''')
s=s.replace('\terc20GenState.TokenPairs = testconstants.ExampleTokenPairs\n\terc20GenState.NativePrecompiles = []string{testconstants.WEVMOSContractMainnet}\n',
            '\terc20GenState.TokenPairs = nil\n\terc20GenState.NativePrecompiles = nil\n')
s=s.replace('mintGenState.Params.MintDenom = testconstants.ExampleAttoDenom','mintGenState.Params.MintDenom = "ataka"')
s=s.replace('mintGenState.Params.MintDenom = "ataka"\n', 'mintGenState.Params.MintDenom = "ataka"\n\\tmintGenState.Minter.Inflation = sdkmath.LegacyZeroDec()\n\\tmintGenState.Minter.AnnualProvisions = sdkmath.LegacyZeroDec()\n\\tmintGenState.Params.InflationRateChange = sdkmath.LegacyZeroDec()\n\\tmintGenState.Params.InflationMax = sdkmath.LegacyZeroDec()\n\\tmintGenState.Params.InflationMin = sdkmath.LegacyZeroDec()\n')
if s==before: raise SystemExit("No genesis substitutions applied")
if "testconstants." not in s: s=s.replace('\ttestconstants "github.com/cosmos/evm/testutil/constants"\n','')
p.write_text(s)
patch("evmd/app.go",'"cosmossdk.io/log/v2"','"cosmossdk.io/log/v2"\n\tsdkmath "cosmossdk.io/math"')
patch("evmd/app.go",
'''func (app *EVMD) EndBlocker(ctx sdk.Context) (sdk.EndBlock, error) {
	return app.ModuleManager.EndBlock(ctx)
}''',
'''func (app *EVMD) EndBlocker(ctx sdk.Context) (sdk.EndBlock, error) {
	response, err := app.ModuleManager.EndBlock(ctx)
	if err != nil { return response, err }
	if err := app.checkTakaSupplyCap(ctx); err != nil { return response, err }
	return response, nil
}

func (app *EVMD) checkTakaSupplyCap(ctx sdk.Context) error {
	const denom = "ataka"
	maxSupply := sdkmath.NewInt(21_000_000).Mul(sdkmath.NewInt(1_000_000_000_000_000_000))
	supply := app.BankKeeper.GetSupply(ctx, denom)
	if supply.Amount.GT(maxSupply) {
		return fmt.Errorf("TAKA maximum supply exceeded: %s %s > %s %s", supply.Amount.String(), denom, maxSupply.String(), denom)
	}
	return nil
}''')
patch("evmd/app.go",
'''	return app.ModuleManager.InitGenesis(ctx, app.appCodec, genesisState)
}''',
'''	response, err := app.ModuleManager.InitGenesis(ctx, app.appCodec, genesisState)
	if err != nil { return response, err }
	if err := app.checkTakaSupplyCap(ctx); err != nil { return nil, fmt.Errorf("invalid Taka genesis: %w", err) }
	return response, nil
}''')
print("Taka node patches applied; EVM chain ID:",chain_id)
PY
echo "Building Taka node from Cosmos EVM ${TAG}..."
make -C "$WORK" build EXAMPLE_BINARY=takad
install -Dm755 "$WORK/build/takad" "$ROOT/.work/bin/takad"
"$ROOT/.work/bin/takad" version
echo "Built development binary: $ROOT/.work/bin/takad"
