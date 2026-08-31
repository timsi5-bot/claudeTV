#!/usr/bin/env bash
# Helps identify this TV's OEM-specific critical packages (the Hisense
# equivalents of the TCL com.tcl.suspension / com.tcl.tv / etc. from the
# original instructions) AND likely bloatware, by keyword-matching the
# real, live package list. Nothing here is disabled automatically -- this
# only prints candidates for you to read and decide on.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_connected

ALL="$ROOT_DIR/measurements/all-packages-live.txt"
adbc shell pm list packages > "$ALL"
sed -i 's/^package://' "$ALL"

echo "=== Likely CRITICAL (input switching / remote / system UI) ==="
echo "    Check each of these before disabling ANYTHING. If one of them"
echo "    is the Inputs/Source panel or the remote/Bluetooth service,"
echo "    add it to protected-packages.txt first."
grep -iE 'hisense|vidaa|tvinput|source|hdmi|quickset|panel|systemui|rcu|remote|bluetooth|pair|input.?method|keyboard' "$ALL" | sort -u || echo "  (none matched -- inspect packages-all.txt manually)"

echo ""
echo "=== Likely JUNK (ads, recommendations, demos, telemetry, unused OEM/voice apps) ==="
echo "    Still confirm with the user before disabling -- this is just a filter."
grep -iE 'recommend|tvrecommendations|demo|screensaver|assistant|voice|wizard|setup|telemetry|analytics|ota|update|promo|ads|doubleclick|partnersetup|feedback|diagnostic' "$ALL" | sort -u || echo "  (none matched)"

echo ""
echo "Full live package list saved to: $ALL"
