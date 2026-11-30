#!/usr/bin/env bash
# Run the TLC model checker on the Splendor spec.
#   ./run.sh                          # Gems.tla with Gems.cfg
#   CFG=GemsDev.cfg ./run.sh          # fast iteration config
#   ./run.sh -simulate -depth 300     # extra args go to TLC
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
JAR="$ROOT/tools/tla2tools.jar"
TLA_VERSION="v1.8.0"
CFG="$(realpath "${CFG:-$ROOT/Gems.cfg}")"
[[ -f "$CFG" ]] || { echo "Missing config: $CFG" >&2; exit 1; }

if [[ ! -f "$JAR" ]]; then
  mkdir -p "$ROOT/tools"
  echo "Downloading tla2tools.jar ($TLA_VERSION)..."
  curl -sSL -o "$JAR" "https://github.com/tlaplus/tlaplus/releases/download/$TLA_VERSION/tla2tools.jar"
fi

cd "$ROOT"
exec mise exec -C "$ROOT" -- java -XX:+UseParallelGC -cp "$JAR" tlc2.TLC \
  -workers auto -metadir "$ROOT/states" -config "$CFG" "$@" "$ROOT/Gems.tla"
