#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEVICE_ID="${1:-emulator-5554}"
ANDROID_SDK_PATH="/opt/homebrew/share/android-commandlinetools"

export ANDROID_HOME="$ANDROID_SDK_PATH"
export ANDROID_SDK_ROOT="$ANDROID_SDK_PATH"
export PATH="$ANDROID_SDK_PATH/platform-tools:$ANDROID_SDK_PATH/emulator:$PATH"

flutter drive \
  --driver="$ROOT_DIR/test_driver/ui_baseline_driver.dart" \
  --target="$ROOT_DIR/integration_test/ui_baseline_test.dart" \
  --dart-define=ENABLE_INTERNAL_SCREENSHOTS=false \
  -d "$DEVICE_ID"
