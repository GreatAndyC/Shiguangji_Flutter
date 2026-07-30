#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
RUN_INTEGRATION="${RUN_INTEGRATION:-0}"
DEVICE_ID="${DEVICE_ID:-}"

cd "$ROOT_DIR"

echo "[QA] 1/4 flutter pub get"
flutter pub get

echo "[QA] 2/4 dart format --set-exit-if-changed"
dart format --output=none --set-exit-if-changed lib test integration_test

echo "[QA] 3/4 dart analyze"
dart analyze lib test integration_test

echo "[QA] 4/4 flutter test"
flutter test

if [[ "$RUN_INTEGRATION" == "1" ]]; then
  if [[ -z "$DEVICE_ID" ]]; then
    echo "RUN_INTEGRATION=1 时必须提供 DEVICE_ID，例如: DEVICE_ID=emulator-5554" >&2
    exit 1
  fi

  echo "[QA] 5/5 flutter drive integration_test/ui_baseline_test.dart"
  flutter drive \
    --driver="$ROOT_DIR/test_driver/ui_baseline_driver.dart" \
    --target="$ROOT_DIR/integration_test/ui_baseline_test.dart" \
    -d "$DEVICE_ID"
fi

echo "[QA] 完成"
