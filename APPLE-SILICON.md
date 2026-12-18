# ShiftIt 2 for Apple silicon, in Liquid Glass

`master` is ShiftIt 2: ShiftIt 1.6.6, tag `version-1.6.6` of
[fikovnik/ShiftIt](https://github.com/fikovnik/ShiftIt), rebuilt natively for arm64 and
redesigned for macOS 26 and later. The original 1.6.6 build is Intel-only: it runs under
Rosetta, and macOS 27 warns that it will not open in macOS 28. Built and tested on
macOS 27.2 with Xcode 27.3 in December 2026. The branch `apple-silicon` has the arm64 build
without the redesign, for macOS 14 and later.

## Liquid Glass redesign

- **Menu bar and menu**: instead of the PNG icon, the gear shift pattern on a rounded plate,
  drawn as a template image (`SIMenuSymbols.menuBarImage`), and an SF Symbol for each action
  in the menu.
  macOS 27 hides menu item images by default, so the items ask to show them. Preferences is
  now **Settings…**.
- **Settings window**: SwiftUI (`ShiftIt/Settings`), with toolbar tabs General, Shortcuts,
  Resize, Anchors and Advanced. It keeps every setting under its old user defaults key, so
  settings and shortcuts carry over. A shortcut field records the next key combination;
  Delete removes the shortcut, Esc keeps it, and two actions with the same shortcut are
  marked. General also offers the hidden setting that cycles Left, Right, Top and Bottom
  through half, a third and two thirds of the screen. The include-drawers checkbox is gone:
  nothing read its key. The GitHub link in General leads to this repository.
- **App icon**: a Liquid Glass icon (`ShiftIt/AppIcon.icon`), the menu bar icon scaled up: a
  frosted white plate with the shift pattern in blue, on a light blue background.
  `scripts/make-app-icon.swift` writes its layers; Icon Composer can refine them.
- **ShortcutRecorder removed**: the Settings window records shortcuts itself, and
  `FMTHotKeyManager` converts modifiers to Carbon flags as ShortcutRecorder did.
- **Open at login** (`FMT/FMTLoginItems.m`): the switch showed off whenever another login
  item came first, even with ShiftIt in the list: the lookup stopped at the first item it
  could resolve. It now searches the whole list. Since 2.1.0, Open at login makes ShiftIt
  its own login item (`SMAppService`, `SILoginItem` in `Settings/SettingsModel.swift`), and
  the first start of 2.1.0 moves an entry in the list over: it removes the entry, then
  registers ShiftIt. Nothing else uses the list.

## From the original project's master

`master` is fikovnik/ShiftIt's `master` merged with ShiftIt 2. After the 1.6.6 release, the original's `master` gained README changes and:

- **Thirds and sixths** (2020, never in a release there): nine actions for wide displays, the left, center and right third of the screen and the top and bottom half of each third. Their default shortcuts are ⌃⌥⌘ with Q W E for the thirds, U I O for the top sixths and J K L for the bottom ones. ShiftIt 2 lists them in the menu and in Settings → Shortcuts. SF Symbols has no icon for the center third or the sixths, so `SIMenuSymbols` cuts each of those from `rectangle.inset.filled` into the outline of `rectangle`, which matches the system's thirds.

## Changes from 1.6.6 on both branches

- **Sparkle removed**: the bundled Sparkle 1.5b6 was Intel-only, and its update feed, from
  the original project, ends at 1.6.6. Removed with it: the "Check for Updates" menu item, the two update controls in
  Preferences and the `SU*` keys in `ShiftIt-Info.plist`.
- **Hot-key dispatch fixed for arm64** (`FMT/FMTHotKeyManager.m`): `objc_msgSend` was
  called without a cast. arm64 has no variadic prototype for it (variadic arguments go on
  the stack there), so it is now cast to the handler's type.
- Deployment target 26.0 (14.0 on `apple-silicon`), arm64 only. The bundle ID
  `org.shiftitapp.ShiftIt` is unchanged, so existing preferences and shortcuts carry over.

## Build

Needs Xcode and the X11 headers from Homebrew (`brew install libx11`). The X11 driver
needs them only to compile; at runtime it loads libX11 itself.

    scripts/build-apple-silicon.sh    # builds ._build/Release/ShiftIt.app

## Signing

macOS ties ShiftIt's Accessibility permission to its signature. An ad-hoc signature changes
with every build, so each new build needs the permission again; builds signed with the same
certificate keep it. The build script signs with the certificate "Local Code Signing" when
the keychain has it (`SIGN_IDENTITY=<name>` picks another one), and ad hoc otherwise. The
releases from 2.0.0 on are signed with it. To make such a certificate, self-signed and valid
for 20 years, with macOS's own `/usr/bin/openssl` (LibreSSL):

    cat > req.cnf <<'EOF'
    [ req ]
    distinguished_name = dn
    prompt = no
    x509_extensions = ext
    [ dn ]
    CN = Local Code Signing
    [ ext ]
    basicConstraints = critical, CA:false
    keyUsage = critical, digitalSignature
    extendedKeyUsage = critical, codeSigning
    subjectKeyIdentifier = hash
    EOF
    /usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 7300 -config req.cnf \
      -set_serial 0x$(/usr/bin/openssl rand -hex 8) -keyout key.pem -out cert.pem
    /usr/bin/openssl pkcs12 -export -inkey key.pem -in cert.pem -name "Local Code Signing" -out id.p12
    security import id.p12 -k ~/Library/Keychains/login.keychain-db -T /usr/bin/codesign
    rm key.pem id.p12

codesign signs with it although macOS does not trust it, and asks for no password. The
signature then names the certificate: `codesign -d -r- ShiftIt.app` shows
`certificate leaf = H"…"`, the same for every build.

## Install and update

1. Quit ShiftIt and replace `/Applications/ShiftIt.app` with the new build.
2. If the installed ShiftIt was signed differently (ad hoc, or with another certificate), run
   `tccutil reset Accessibility org.shiftitapp.ShiftIt`: the old Accessibility grant belongs
   to the old signature.
3. Start ShiftIt. After a reset, switch it on in System Settings → Privacy & Security →
   Accessibility
   (`open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"`),
   then click **Check Again** in ShiftIt's dialog. Its **Open System Settings** button
   opens that page too (since 2.1.0; before, it was "Open System Preferences", which did not
   reach it on current macOS).

ShiftIt has no updater (see Sparkle above): to update, install a newer release or build as
above. When both are signed with the same certificate, ShiftIt keeps its Accessibility
permission, so there is nothing to reset or switch on.

The latest release holds this branch's build as a zip, and `v1.6.6-arm64` the
`apple-silicon` build. Browsers quarantine downloads, and Gatekeeper refuses apps that Apple
has not notarized, so download with `gh release download -R videlov/ShiftIt`, or run
`xattr -dr com.apple.quarantine ShiftIt.app` after unzipping.

## License

ShiftIt: GNU General Public License v3 (see README.md).
