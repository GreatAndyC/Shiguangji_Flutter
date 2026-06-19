#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEVICE_ID="${1:-emulator-5554}"
OUTPUT_DIR="${2:-$ROOT_DIR/docs/ui-baseline/flutter/android-generated}"
ANDROID_SDK_PATH="/opt/homebrew/share/android-commandlinetools"
PACKAGE_NAME="org.caoyueyang.shiguangji_flutter"
UI_DUMP_PATH="/tmp/shiguangji_android_ui_dump.xml"
RUN_ANDROID_UI_TEST="${RUN_ANDROID_UI_TEST:-1}"

export ANDROID_HOME="$ANDROID_SDK_PATH"
export ANDROID_SDK_ROOT="$ANDROID_SDK_PATH"
export PATH="$ANDROID_SDK_PATH/platform-tools:$ANDROID_SDK_PATH/emulator:$PATH"

mkdir -p "$OUTPUT_DIR"

capture_window() {
  local output_path="$1"
  local window_bounds

  window_bounds="$(
    osascript <<'APPLESCRIPT'
tell application "System Events"
  tell process "qemu-system-aarch64"
    set emulatorWindow to first window whose name contains "Android Emulator -"
    set frontmost to true
    set position of emulatorWindow to {100, 100}
    perform action "AXRaise" of emulatorWindow
    delay 0.2
    set {xPos, yPos} to position of emulatorWindow
    set {windowWidth, windowHeight} to size of emulatorWindow
    return (xPos as text) & "," & (yPos as text) & "," & (windowWidth as text) & "," & (windowHeight as text)
  end tell
end tell
APPLESCRIPT
  )"

  screencapture -x -R"$window_bounds" "$output_path"
}

dump_ui() {
  adb -s "$DEVICE_ID" shell uiautomator dump /sdcard/window_dump.xml >/dev/null
  adb -s "$DEVICE_ID" pull /sdcard/window_dump.xml "$UI_DUMP_PATH" >/dev/null
}

node_center() {
  local query="$1"

  python3 - "$UI_DUMP_PATH" "$query" <<'PY'
import re
import sys
import xml.etree.ElementTree as ET

dump_path, query = sys.argv[1], sys.argv[2]
root = ET.parse(dump_path).getroot()

for node in root.iter("node"):
    candidates = [node.attrib.get("text", ""), node.attrib.get("content-desc", "")]
    if any(text == query or text.startswith(query + "\n") for text in candidates if text):
        bounds = node.attrib.get("bounds", "")
        match = re.fullmatch(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", bounds)
        if not match:
            continue
        left, top, right, bottom = map(int, match.groups())
        print(f"{(left + right) // 2} {(top + bottom) // 2}")
        sys.exit(0)

sys.exit(1)
PY
}

has_node() {
  local query="$1"

  dump_ui
  node_center "$query" >/dev/null 2>&1
}

wait_for_node() {
  local query="$1"

  for _ in {1..20}; do
    if has_node "$query"; then
      return 0
    fi
    sleep 1
  done

  echo "未找到节点: $query" >&2
  return 1
}

wait_for_node_with_scroll() {
  local query="$1"

  for _ in {1..6}; do
    if has_node "$query"; then
      return 0
    fi
    adb -s "$DEVICE_ID" shell input swipe 540 1800 540 700 250 >/dev/null
    sleep 1
  done

  echo "滚动后仍未找到节点: $query" >&2
  return 1
}

tap_node() {
  local query="$1"
  local center

  wait_for_node "$query"
  center="$(node_center "$query")"
  adb -s "$DEVICE_ID" shell input tap ${center}
}

tap_node_with_scroll() {
  local query="$1"
  local center

  wait_for_node_with_scroll "$query"
  center="$(node_center "$query")"
  adb -s "$DEVICE_ID" shell input tap ${center}
}

go_back_to_settings() {
  adb -s "$DEVICE_ID" shell input keyevent 4 >/dev/null
  wait_for_node_with_scroll "AI 服务设置"
}

capture_settings_subpage() {
  local entry_label="$1"
  local page_title="$2"
  local output_name="$3"

  tap_node_with_scroll "$entry_label"
  wait_for_node "$page_title"
  sleep 1
  capture_window "$OUTPUT_DIR/$output_name"
  go_back_to_settings
  sleep 1
}

go_home_tab() {
  tap_node "首页"
  sleep 2
}

open_home_floating_menu() {
  adb -s "$DEVICE_ID" shell input tap 950 1960 >/dev/null
  sleep 1
}

capture_home_subpage() {
  local entry_label="$1"
  local page_title="$2"
  local output_name="$3"

  go_home_tab
  open_home_floating_menu
  tap_node "$entry_label"
  wait_for_node "$page_title"
  sleep 1
  capture_window "$OUTPUT_DIR/$output_name"
  adb -s "$DEVICE_ID" shell input keyevent 4 >/dev/null
  sleep 1
}

if [[ "$RUN_ANDROID_UI_TEST" == "1" ]]; then
  echo "1/4 运行 Android UI 集成测试"
  bash "$ROOT_DIR/scripts/test_android_ui.sh" "$DEVICE_ID"
else
  echo "1/4 跳过 Android UI 集成测试 (RUN_ANDROID_UI_TEST=$RUN_ANDROID_UI_TEST)"
fi

echo "2/4 构建并安装常规 Android 调试包"
flutter build apk --debug --target lib/main.dart >/dev/null
adb -s "$DEVICE_ID" uninstall "$PACKAGE_NAME" >/dev/null 2>&1 || true
adb -s "$DEVICE_ID" install build/app/outputs/flutter-apk/app-debug.apk >/dev/null
adb -s "$DEVICE_ID" shell am start -n "$PACKAGE_NAME/.MainActivity" >/dev/null
sleep 4

echo "3/4 采集 Android UI 截图"
capture_window "$OUTPUT_DIR/01-android-onboarding-window.png"

tap_node "先体验，不填资料"
sleep 3
capture_window "$OUTPUT_DIR/02-android-home-window.png"

tap_node "统计"
sleep 2
capture_window "$OUTPUT_DIR/03-android-stats-window.png"

tap_node "历史"
sleep 2
capture_window "$OUTPUT_DIR/04-android-history-window.png"

tap_node "AI"
sleep 2
capture_window "$OUTPUT_DIR/05-android-ai-window.png"

tap_node "设置"
sleep 2
capture_window "$OUTPUT_DIR/06-android-settings-window.png"

capture_settings_subpage "健康信息" "健康数据" "07-android-settings-health-window.png"
capture_settings_subpage "AI 服务设置" "AI 服务设置" "08-android-settings-ai-service-window.png"
capture_settings_subpage "通用设置" "通用设置" "09-android-settings-general-window.png"
capture_settings_subpage "关于 & 帮助" "关于 & 帮助" "10-android-settings-about-window.png"
capture_home_subpage "记录饮水" "添加记录" "11-android-water-entry-window.png"
capture_home_subpage "记录体重" "当前体重" "12-android-weight-entry-window.png"
capture_home_subpage "记录运动" "运动内容" "13-android-exercise-entry-window.png"

echo "4/4 Android UI 流程完成"
echo "输出目录: $OUTPUT_DIR"
