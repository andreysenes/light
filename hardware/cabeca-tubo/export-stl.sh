#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
SCAD="$DIR/case_cabeca_tubo.scad"
OUT="$DIR/stl"
mkdir -p "$OUT"

for part in base prateleira tampa pinos; do
  echo "Exporting $part..."
  openscad -q -D "PART=\"$part\"" -o "$OUT/case_${part}.stl" "$SCAD"
done

echo "Done: $OUT"
