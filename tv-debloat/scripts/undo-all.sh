#!/usr/bin/env bash
# The single command that undoes everything: re-enables every package
# this toolkit ever disabled, based on kapatilanlar.txt.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_connected

[ -s "$LOG_FILE" ] || { echo "Log file is empty, nothing to undo."; exit 0; }

mapfile -t PKGS < <(awk -F'\t' '$3=="disabled" {print $2}' "$LOG_FILE" | sort -u)

echo "Re-enabling ${#PKGS[@]} package(s) total:"
printf '  - %s\n' "${PKGS[@]}"
read -r -p "Confirm? [y/N] " CONFIRM
[ "$CONFIRM" = "y" ] || [ "$CONFIRM" = "Y" ] || { echo "Aborted."; exit 0; }

for pkg in "${PKGS[@]}"; do
  echo "Enabling $pkg ..."
  adbc shell pm enable "$pkg" || echo "  FAILED to enable $pkg" >&2
  printf '%s\t%s\tre-enabled\t(undo-all)\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$pkg" >> "$LOG_FILE"
done
echo "Done. Everything this toolkit disabled has been re-enabled."
