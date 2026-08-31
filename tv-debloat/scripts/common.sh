# Shared helpers for the tv-debloat scripts. Sourced, not run directly.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# shellcheck disable=SC1091
source "$ROOT_DIR/tv.conf"

SERIAL="${TV_IP}:${TV_PORT}"
LOG_FILE="$ROOT_DIR/kapatilanlar.txt"
PROTECTED_FILE="$ROOT_DIR/protected-packages.txt"

adbc() {
  adb -s "$SERIAL" "$@"
}

require_connected() {
  if ! adb devices | grep -q "^${SERIAL}[[:space:]]device$"; then
    echo "TV not connected as $SERIAL (or unauthorized)." >&2
    echo "Run: adb connect $SERIAL   (and approve the dialog on the TV screen)" >&2
    echo "If it says 'unauthorized', approve the popup on the TV, then re-run." >&2
    exit 1
  fi
}

is_protected() {
  local pkg="$1"
  # exact match against protected-packages.txt (ignoring blank lines/comments)
  if grep -vE '^\s*(#|$)' "$PROTECTED_FILE" | grep -qxF "$pkg"; then
    return 0
  fi
  # wildcard rule: any *.inputmethod.* package (on-screen keyboards)
  case "$pkg" in
    *inputmethod*) return 0 ;;
  esac
  return 1
}
