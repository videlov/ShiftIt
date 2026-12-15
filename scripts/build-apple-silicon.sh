#!/bin/bash
# Build ShiftIt natively for Apple silicon (arm64), signed with the certificate
# "Local Code Signing" when the keychain has it, else ad hoc (see APPLE-SILICON.md).
# Needs Xcode and the X11 headers from Homebrew (brew install libx11): the X11 driver needs
# them only to compile; at runtime it loads libX11 itself, and ShiftIt works without it.
# Output: ._build/Release/ShiftIt.app (._build is in .gitignore). See APPLE-SILICON.md.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=$ROOT/._build
MIN=26.0   # the Settings window and the app icon use Liquid Glass, new in macOS 26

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
# The Accessibility permission belongs to the signature: builds signed with the same
# certificate keep it, while an ad-hoc signature changes with every build.
IDENTITY=${SIGN_IDENTITY:-Local Code Signing}
CERT=$(security find-certificate -c "$IDENTITY" -Z 2>/dev/null | awk '/SHA-1/ {print $NF; exit}' || true)
if [ -n "$CERT" ]; then
  echo "== signing with \"$IDENTITY\""
  codesign --force --timestamp=none --preserve-metadata=entitlements --sign "$CERT" "$APP"
else
  echo "== no certificate \"$IDENTITY\" in the keychain: signed ad hoc"
fi
codesign --verify --deep --strict "$APP"
echo "Built $APP"
find "$APP" -type f -perm -u+x | while read -r f; do a=$(lipo -archs "$f" 2>/dev/null) && echo "  $a  ${f#"$APP"/}"; done
