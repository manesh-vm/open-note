#!/usr/bin/env bash
# Runs the Firestore security rules tests against the local emulator.
# Needs Node.js, Java and the Firebase CLI (npm i -g firebase-tools).
set -euo pipefail
cd "$(dirname "$0")/.."

(cd test_rules && npm install --no-audit --no-fund)
# The Firebase CLI can shadow `node` with its own bundled one, so pass the absolute path.
NODE="$(command -v node)"
firebase emulators:exec --only firestore --project demo-open-note "cd test_rules && '$NODE' --test rules.test.mjs"
