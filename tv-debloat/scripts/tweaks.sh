#!/usr/bin/env bash
# Halves animation speeds and trims app caches. Safe, fully reversible
# (animation scales default back to 1.0, and freed caches just get
# rebuilt by apps as needed).
#
# Usage: ./tweaks.sh [cache-size-to-free]
#   e.g. ./tweaks.sh 1G     (default: 500M)
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_connected

CACHE_SIZE="${1:-500M}"

echo "Halving animation speeds..."
adbc shell settings put global window_animation_scale 0.5
adbc shell settings put global transition_animation_scale 0.5
adbc shell settings put global animator_duration_scale 0.5

echo "Trimming app caches (freeing up to $CACHE_SIZE)..."
adbc shell pm trim-caches "$CACHE_SIZE"

echo "Done. To revert animations: adb -s $SERIAL shell settings put global window_animation_scale 1 (and same for the other two)."
