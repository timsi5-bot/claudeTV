#!/usr/bin/env bash
# Disables up to 10 packages with `pm disable-user --user 0` (never
# uninstall), refuses anything in protected-packages.txt, and logs every
# change to kapatilanlar.txt with the exact undo command.
#
# Usage: ./disable-batch.sh batch1.txt
# (one package name per line, blank lines and #comments ignored)
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_connected

BATCH_FILE="${1:?Usage: disable-batch.sh <file-with-package-names>}"
[ -f "$BATCH_FILE" ] || { echo "No such file: $BATCH_FILE" >&2; exit 1; }

mapfile -t PKGS < <(grep -vE '^\s*(#|$)' "$BATCH_FILE")

if [ "${#PKGS[@]}" -eq 0 ]; then
  echo "No packages found in $BATCH_FILE" >&2
  exit 1
fi
if [ "${#PKGS[@]}" -gt 10 ]; then
  echo "Batch has ${#PKGS[@]} packages -- max 10 per batch. Split it up." >&2
  exit 1
fi

for pkg in "${PKGS[@]}"; do
  if is_protected "$pkg"; then
    echo "REFUSING: '$pkg' is on the protected list (or is a keyboard/inputmethod). Not touching it." >&2
    exit 1
  fi
done

echo "About to disable ${#PKGS[@]} package(s):"
printf '  - %s\n' "${PKGS[@]}"
read -r -p "Confirm? [y/N] " CONFIRM
[ "$CONFIRM" = "y" ] || [ "$CONFIRM" = "Y" ] || { echo "Aborted."; exit 0; }

STAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
for pkg in "${PKGS[@]}"; do
  echo "Disabling $pkg ..."
  if adbc shell pm disable-user --user 0 "$pkg"; then
    printf '%s\t%s\tdisabled\tUndo: adb -s %s shell pm enable %s\n' \
      "$STAMP" "$pkg" "$SERIAL" "$pkg" >> "$LOG_FILE"
  else
    echo "  FAILED to disable $pkg (maybe already disabled or wrong name) -- skipping log entry" >&2
  fi
done

echo ""
echo "Done. Logged to $LOG_FILE"
echo ""
echo "STOP HERE. Before the next batch, on the TV remote check:"
echo "  - Inputs/Source button still opens the input menu"
echo "  - You can switch to an HDMI input"
echo "  - Netflix opens"
echo "  - YouTube opens"
echo "  - Sound works"
echo "  - The on-screen keyboard pops up (e.g. in the YouTube search box)"
echo "If anything is broken, run: ./undo-last-batch.sh"
