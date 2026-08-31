#!/usr/bin/env bash
# Re-enables every package from the most recent batch timestamp in
# kapatilanlar.txt (rule 7: "if something breaks, re-enable the last
# batch first, then narrow it down one package at a time").
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_connected

[ -s "$LOG_FILE" ] || { echo "Log file is empty, nothing to undo."; exit 0; }

LAST_STAMP=$(tail -n 1 "$LOG_FILE" | cut -f1)
# All entries sharing the same batch: everything logged in the same
# disable-batch.sh run gets the same timestamp.
mapfile -t PKGS < <(awk -F'\t' -v s="$LAST_STAMP" '$1==s && $3=="disabled" {print $2}' "$LOG_FILE")

echo "Re-enabling last batch (timestamp $LAST_STAMP): ${#PKGS[@]} package(s)"
for pkg in "${PKGS[@]}"; do
  echo "Enabling $pkg ..."
  adbc shell pm enable "$pkg" || echo "  FAILED to enable $pkg" >&2
  printf '%s\t%s\tre-enabled\t(undo of batch %s)\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$pkg" "$LAST_STAMP" >> "$LOG_FILE"
done
echo "Done."
