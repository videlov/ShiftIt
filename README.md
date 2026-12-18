<h1><img src="docs/icon.png" width="72" height="72" valign="middle"/> ShiftIt</h1>

ShiftIt moves and resizes windows with keyboard shortcuts: to a half, a quarter, a third or a sixth of the screen, to the middle, to the whole screen or to another display.

This repository continues [fikovnik/ShiftIt](https://github.com/fikovnik/ShiftIt), which is looking for a new maintainer ([#296](https://github.com/fikovnik/ShiftIt/issues/296)) and has had no release since 1.6.6 in 2018. Its `master` is **ShiftIt 2**, for macOS 26 and later on Apple silicon:

- built natively for Apple silicon, and redesigned in Liquid Glass
- a new menu bar icon and app icon, and SF Symbols in the menu
- a SwiftUI Settings window, and clearer names for the actions
- the thirds and sixths of the screen from the original's `master`, which it never released

[CHANGELOG.md](CHANGELOG.md) lists the changes, and [help.md](help.md) explains every action and setting. ShiftIt 1.6.6 as it was, rebuilt for Apple silicon for macOS 14 and later, is the release [v1.6.6-arm64](https://github.com/videlov/ShiftIt/releases/tag/v1.6.6-arm64), from the branch [`apple-silicon`](https://github.com/videlov/ShiftIt/tree/apple-silicon).

## Use

Press a shortcut, and ShiftIt moves the front window. The default shortcuts all start with ⌃⌥⌘:

| Keys | Actions |
| --- | --- |
| ← → ↑ ↓ | Left, Right, Top and Bottom half |
| 1 2 3 4 | Top Left, Top Right, Bottom Left and Bottom Right quarter |
| Q W E | Left, Center and Right Third |
| U I O, J K L | the sixths: the top and the bottom half of each third |
| C, Z, M, F | Center, Zoom, Maximize, Toggle Full Screen |
| = − | Make Larger, Make Smaller |
| N P | Next Display, Previous Display |

The menu bar menu lists the actions with their shortcuts, and choosing one moves the front window too:

<img src="docs/menu.png" width="309" alt="The ShiftIt menu: the halves, the corners, the thirds, the sixths, Center, Zoom, Maximize, Toggle Full Screen, Make Larger, Make Smaller, Next Display and Previous Display with their shortcuts, then Settings… and Quit ShiftIt"/>

To change a shortcut, choose Settings… in the menu, then Shortcuts. Click a shortcut and type the new one: Delete removes it, Esc keeps the old one, and a shortcut that two actions share is marked.

<img src="docs/settings-shortcuts.png" width="652" alt="Settings, Shortcuts: the actions in groups, each with its shortcut"/>

ShiftIt moves the windows of most apps, and those of X11 apps in XQuartz too: see the [FAQ](#does-shiftit-move-the-windows-of-x11-apps).

## Install

1. Download the zip of the latest release from [Releases](https://github.com/videlov/ShiftIt/releases) and unzip it. With the GitHub CLI: `gh release download -R videlov/ShiftIt`.
2. Apple hasn't notarized this build, so macOS refuses to open it after a download in a browser. Run `xattr -dr com.apple.quarantine ShiftIt.app` first.
3. Quit ShiftIt if it runs, and move ShiftIt.app to /Applications, replacing the old one.
4. Open ShiftIt and switch it on in System Settings → Privacy & Security → Accessibility. ShiftIt needs this to move windows.

ShiftIt has no updater: install a newer release the same way. The releases from 2.0.0 on are signed with the same certificate, so an update keeps the Accessibility permission. Coming from ShiftIt 1, or from a build signed ad hoc, run `tccutil reset Accessibility org.shiftitapp.ShiftIt` before you open the new version, and switch it on again. Settings and shortcuts carry over from ShiftIt 1.

## FAQ

##### The menu bar icon is gone. How do I get it back?

Show in menu bar is off. Open ShiftIt again, for example in the Finder: it shows Settings. Turn on Show in menu bar in General.

##### How do I make Left, Right, Top and Bottom go through other sizes?

Turn on Cycle sizes when repeating an action in Settings → General. Pressing Left again then makes the window a third of the screen wide, pressing it once more two thirds, then half again, and so on. Right, Top and Bottom work the same way. Without it, pressing the shortcut again changes nothing.

In Terminal, `defaults write org.shiftitapp.ShiftIt multipleActionsCycleWindowSizes -bool YES` turns it on, and `-bool NO` off.

##### I pressed a shortcut, but nothing happened. Why?

- ShiftIt needs the Accessibility permission: see the next question.
- Another app may use the same keys: choose another shortcut in Settings → Shortcuts.
- Some apps don't let other apps move their windows, or only within limits. The original project's wiki has a [list of known problems](https://github.com/fikovnik/ShiftIt/wiki/Application-Compatibility-Issues), from ShiftIt 1. If your app isn't on it, please [open an issue](https://github.com/videlov/ShiftIt/issues).

##### How do I repair the Accessibility permission?

In System Settings → Privacy & Security → Accessibility, switch ShiftIt off and on again. If that doesn't help, select ShiftIt there and remove it with −, or run

```sh
tccutil reset Accessibility org.shiftitapp.ShiftIt
```

then open ShiftIt and switch it on again when it asks. macOS ties the permission to the app's signature: a build signed ad hoc needs this after every update, while the releases here are all signed with one certificate and keep it.

##### The window didn't end up where I expected. Why?

ShiftIt moves windows through the Accessibility features of macOS, and apps react to it differently. Some, such as Terminal, change their size only in steps, so the window stops short of the screen's edge: Settings → Anchors moves such windows onto the edge. If that isn't it, please [open an issue](https://github.com/videlov/ShiftIt/issues) and attach a debug log, which Settings → Advanced writes.

##### Does ShiftIt move the windows of X11 apps?

Yes, those in [XQuartz](https://www.xquartz.org), with every action but Zoom and Toggle Full Screen, which X11 windows don't have. ShiftIt reaches XQuartz through the display that XQuartz sets up when you log in, so after installing XQuartz, log out and in again, as its installer asks. Tested with XQuartz 2.8.7 on macOS 27.2.1.

## Build

You need Xcode 27 or later and the X11 headers from Homebrew (`brew install libx11`). Then run:

```
scripts/build-apple-silicon.sh
```

The app is then in `._build/Release/ShiftIt.app`. The script signs it with a certificate named "Local Code Signing" if your keychain has one, and ad hoc otherwise. macOS forgets the Accessibility permission of an app signed ad hoc at every build. [APPLE-SILICON.md](APPLE-SILICON.md) says what changed for Apple silicon and how to make such a certificate, and [RELEASE_SETUP.md](RELEASE_SETUP.md) how a release is made.

Development happens on `master`, and contributions are welcome.

## Alternatives

[Hammerspoon](https://www.hammerspoon.org) can do what ShiftIt does, from a Lua script: the [ShiftIt Spoon](https://github.com/peterklijn/hammerspoon-shiftit) brings ShiftIt's actions and shortcuts, and the original project's wiki has a [step-by-step guide](https://github.com/fikovnik/ShiftIt/wiki/The-Hammerspoon-Alternative).

## Credits and license

ShiftIt is by Filip Krikava and contributors ([fikovnik/ShiftIt](https://github.com/fikovnik/ShiftIt)), a rewrite of the original [ShiftIt](https://code.google.com/archive/p/shiftit) by Aravindkumar Rajendiran. JetBrains supported the original project with licenses for its AppCode IDE.

ShiftIt is free software under the [GNU General Public License v3](https://www.gnu.org/licenses/gpl-3.0.html).
