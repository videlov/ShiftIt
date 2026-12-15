#!/bin/bash
# Build ShiftIt natively for Apple silicon (arm64), signed ad hoc.
# Needs Xcode and the X11 headers from Homebrew (brew install libx11): the X11 driver needs
# them only to compile; at runtime it loads libX11 itself, and ShiftIt works without it.
# Output: ._build/Release/ShiftIt.app (._build is in .gitignore). See APPLE-SILICON.md.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=$ROOT/._build
MIN=14.0   # any macOS that runs on Apple silicon would do; ShiftIt needs nothing newer

echo "== ShortcutRecorder.framework for arm64, from vendor/ShortcutRecorder"
xcrun clang -arch arm64 -mmacosx-version-min=$MIN -dynamiclib -O2 -Wno-deprecated-declarations \
  -install_name @loader_path/../Frameworks/ShortcutRecorder.framework/Versions/A/ShortcutRecorder \
  -compatibility_version 1.0.0 -current_version 1.0.0 -framework Cocoa -framework Carbon \
  "$ROOT"/vendor/ShortcutRecorder/*.m \
  -o "$ROOT/ShiftIt/ShortcutRecorder.framework/Versions/A/ShortcutRecorder"

echo "== X11 headers, for compiling only"
X11=$(brew --prefix 2>/dev/null || true)/include/X11
[ -f "$X11/Xlib.h" ] || { echo "X11 headers not found: run brew install libx11" >&2; exit 1; }
rm -rf "$OUT/x11-include" && mkdir -p "$OUT/x11-include" && cp -RL "$X11" "$OUT/x11-include/"

echo "== xcodebuild (log: $OUT/build.log)"
if ! xcodebuild -project "$ROOT/ShiftIt/ShiftIt.xcodeproj" -target ShiftIt -configuration Release \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=NO MACOSX_DEPLOYMENT_TARGET=$MIN \
  "HEADER_SEARCH_PATHS=\$(inherited) $OUT/x11-include" \
  CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= \
  SYMROOT="$OUT" OBJROOT="$OUT/obj" build > "$OUT/build.log" 2>&1; then
  grep -E '(error|fatal):' "$OUT/build.log" | grep -v -e DVT -e CoreSimulator | sort -u
  exit 1
fi

APP=$OUT/Release/ShiftIt.app
codesign --verify --deep --strict "$APP"
echo "Built $APP"
find "$APP" -type f -perm -u+x | while read -r f; do a=$(lipo -archs "$f" 2>/dev/null) && echo "  $a  ${f#"$APP"/}"; done
