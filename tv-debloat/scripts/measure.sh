#!/usr/bin/env bash
# Captures dumpsys meminfo + package lists to a timestamped folder so you
# can diff "before" vs "after".
#
# Usage: ./measure.sh before|after|<any-label>
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_connected

LABEL="${1:-snapshot}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT_DIR="$ROOT_DIR/measurements/${LABEL}-${STAMP}"
mkdir -p "$OUT_DIR"

echo "Capturing meminfo..."
adbc shell dumpsys meminfo > "$OUT_DIR/meminfo.txt"

echo "Capturing package lists..."
adbc shell pm list packages -s > "$OUT_DIR/packages-system.txt"
adbc shell pm list packages -d > "$OUT_DIR/packages-disabled.txt"
adbc shell pm list packages -e > "$OUT_DIR/packages-enabled.txt"
adbc shell pm list packages > "$OUT_DIR/packages-all.txt"

TOTAL_RAM=$(grep -m1 "Total RAM:" "$OUT_DIR/meminfo.txt" || true)
FREE_RAM=$(grep -m1 "Free RAM:" "$OUT_DIR/meminfo.txt" || true)
USED_RAM=$(grep -m1 "Used RAM:" "$OUT_DIR/meminfo.txt" || true)

echo ""
echo "Saved to: $OUT_DIR"
echo "$TOTAL_RAM"
echo "$FREE_RAM"
echo "$USED_RAM"
echo "System packages: $(wc -l < "$OUT_DIR/packages-system.txt")"
echo "Disabled packages: $(wc -l < "$OUT_DIR/packages-disabled.txt")"
