#!/usr/bin/env bash
# Prints which package is currently set as the HOME launcher. Use this to
# confirm FLauncher is actually active BEFORE disabling
# com.google.android.apps.tv.launcherx, and again after rebooting.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_connected

adbc shell cmd package resolve-activity -a android.intent.action.MAIN -c android.intent.category.HOME | grep -i packageName || true
