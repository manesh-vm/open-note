#!/usr/bin/env bash
# Runs the app against the local Firebase emulators.
#
# The CSP in web/index.html blocks localhost, so this script temporarily allows the
# emulator ports and restores the file when you stop it (Ctrl+C).
#
# Usage: tool/run_local.sh [flutter-device]   (default: chrome)
set -euo pipefail
cd "$(dirname "$0")/.."

backup="$(mktemp)"
cp web/index.html "$backup"
emulators_pid=""

cleanup() {
  cp "$backup" web/index.html
  rm -f "$backup"
  if [ -n "$emulators_pid" ]; then kill "$emulators_pid" 2>/dev/null || true; fi
}
trap cleanup EXIT INT TERM

sed -i.bak "s|connect-src 'self'|connect-src 'self' http://localhost:8080 http://localhost:9099|" web/index.html
rm -f web/index.html.bak

firebase emulators:start --only firestore,auth --project open-note-792d9 &
emulators_pid=$!

flutter run -d "${1:-chrome}" --web-port 5055 --dart-define=USE_EMULATOR=true
