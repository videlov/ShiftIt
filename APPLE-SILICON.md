# ShiftIt 1.6.6 for Apple silicon

This branch (`apple-silicon`) is ShiftIt 1.6.6, tag `version-1.6.6` of
[fikovnik/ShiftIt](https://github.com/fikovnik/ShiftIt), rebuilt natively for arm64. The
original 1.6.6 build is Intel-only: it runs under Rosetta, and macOS 27 warns that it will
not open in macOS 28. Built and tested on macOS 27.2 with Xcode 27.3 in December 2026.

## Changes from 1.6.6

- **ShortcutRecorder.framework** (the shortcut fields in Preferences): the bundled 1.0
  binary was i386/x86_64 only. It is rebuilt for arm64 from `vendor/ShortcutRecorder`,
  the ShortcutRecorder 1.x sources with headers identical to the framework's, copied from
  [TermiT/Flycut](https://github.com/TermiT/Flycut) at commit `8a24014` (BSD license).
  The Interface Builder 3 plug-in inside the framework is removed.
- **Sparkle removed**: the bundled Sparkle 1.5b6 was Intel-only, and ShiftIt gets no more
  updates. Removed with it: the "Check for Updates" menu item, the two update controls in
  Preferences and the `SU*` keys in `ShiftIt-Info.plist`.
- **Hot-key dispatch fixed for arm64** (`FMT/FMTHotKeyManager.m`): `objc_msgSend` was
  called without a cast. arm64 has no variadic prototype for it (variadic arguments go on
  the stack there), so it is now cast to the handler's type.
- Deployment target 14.0, arm64 only, signed ad hoc. The bundle ID
  `org.shiftitapp.ShiftIt` is unchanged, so existing preferences and shortcuts carry over.

## Build

Needs Xcode and the X11 headers from Homebrew (`brew install libx11`). The X11 driver
needs them only to compile; at runtime it loads libX11 itself.

    scripts/build-apple-silicon.sh    # builds ._build/Release/ShiftIt.app

## Install

1. Quit ShiftIt and replace `/Applications/ShiftIt.app` with the new build.
2. Run `tccutil reset Accessibility org.shiftitapp.ShiftIt`: the old Accessibility grant
   belongs to the old signature. An ad-hoc signature changes with every build, so do this
   after each rebuild.
3. Start ShiftIt, switch it on in System Settings → Privacy & Security → Accessibility
   (`open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"`),
   then click **Recheck** in ShiftIt's dialog. The dialog's "Open System Preferences"
   button does not reach that page on current macOS.

The release `v1.6.6-arm64` holds the built app as a zip. Browsers quarantine downloads,
and Gatekeeper refuses ad-hoc-signed apps from the internet, so download it with
`gh release download v1.6.6-arm64 -R videlov/ShiftIt`, or run
`xattr -dr com.apple.quarantine ShiftIt.app` after unzipping.

## License

ShiftIt: GNU General Public License v3 (see README.md). ShortcutRecorder: BSD (see the
file headers in `vendor/ShortcutRecorder`).
