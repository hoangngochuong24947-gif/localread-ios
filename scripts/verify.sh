#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
repo_root=$(dirname "$script_dir")
cd "$repo_root"

command -v xcodegen >/dev/null 2>&1 || {
  echo "XcodeGen is required. Install it with: brew install xcodegen" >&2
  exit 1
}

xcodegen generate
swift test

build_log=".build/localread-xcodebuild.log"
if xcodebuild \
    -project LocalRead.xcodeproj \
    -scheme LocalRead \
    -configuration Debug \
    -destination 'generic/platform=iOS' \
    -derivedDataPath DerivedData \
    CODE_SIGNING_ALLOWED=NO \
    build >"$build_log" 2>&1; then
  cat "$build_log"
elif grep -Eq 'Found no destinations|Unable to find a destination|iOS [0-9.]+ is not installed' "$build_log"; then
  cat "$build_log"
  echo "iOS platform destination unavailable; running SDK typecheck instead."
  # The SDK can typecheck the complete target even while Xcode downloads its device support component.
  xcrun --sdk iphoneos swiftc \
    -typecheck \
    -target arm64-apple-ios17.0 \
    -module-name LocalRead \
    -swift-version 5 \
    $(find LocalRead -name '*.swift' -print | sort)
else
  cat "$build_log"
  exit 1
fi
