#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEVICE_ID="${1:-B54D5676-1498-41FC-B1BD-A3FA8A87B177}"
OUTPUT_DIR="${2:-$ROOT_DIR/docs/ui-baseline/flutter/generated}"

ANDROID_SDK_PATH="/opt/homebrew/share/android-commandlinetools"

if [[ -d "$ANDROID_SDK_PATH" ]]; then
  export ANDROID_HOME="$ANDROID_SDK_PATH"
  export ANDROID_SDK_ROOT="$ANDROID_SDK_PATH"
  export PATH="$ANDROID_SDK_PATH/platform-tools:$ANDROID_SDK_PATH/emulator:$PATH"
fi

mkdir -p "$OUTPUT_DIR"

UI_BASELINE_OUTPUT_DIR="$OUTPUT_DIR" \
flutter drive \
  --driver="$ROOT_DIR/test_driver/ui_baseline_driver.dart" \
  --target="$ROOT_DIR/integration_test/ui_baseline_test.dart" \
  -d "$DEVICE_ID"
