<h1><img src="docs/icon.png" width="72" height="72" valign="middle"/> ShiftIt</h1>

*Managing window size and position in macOS*

> **This repository** continues [fikovnik/ShiftIt](https://github.com/fikovnik/ShiftIt), which is looking for a new maintainer ([#296](https://github.com/fikovnik/ShiftIt/issues/296)) and has had no release since 1.6.6 in 2018. `master` is **ShiftIt 2**: rebuilt natively for Apple silicon and redesigned in Liquid Glass for macOS 26 and later, with a new menu bar icon, a SwiftUI Settings window, a new app icon, and the actions for thirds and sixths of the screen from the original's `master`. [APPLE-SILICON.md](APPLE-SILICON.md) has the details.
>
> **ShiftIt 1.6.6** as it was, rebuilt for Apple silicon for macOS 14 and later, is the release [v1.6.6-arm64](https://github.com/videlov/ShiftIt/releases/tag/v1.6.6-arm64), from the branch [`apple-silicon`](https://github.com/videlov/ShiftIt/tree/apple-silicon).

# About

ShiftIt is an application for macOS that allows you to quickly manipulate window position and size using keyboard shortcuts.
It intends to become a full featured window organizer for macOS.
It is a complete rewrite of the original [ShiftIt](http://code.google.com/p/shiftit/) by Aravindkumar Rajendiran which is not longer under development.
For discussing any sort of stuff about this app, please create a [new issue](https://github.com/videlov/ShiftIt/issues).

License: [GNU General Public License v3](http://www.gnu.org/licenses/gpl.html)

Change logs: the [releases](https://github.com/videlov/ShiftIt/releases) have the notes of ShiftIt 2, and the [release](release) folder those of the original project up to 1.6.6.


## Download

Builds for Apple silicon are in the [releases](https://github.com/videlov/ShiftIt/releases) of this repository: ShiftIt 2 for macOS 26 and later, and ShiftIt 1.6.6 for macOS 14 and later. The original builds for OSX 10.7 and later, Intel only, are in the [releases of fikovnik/ShiftIt](https://github.com/fikovnik/ShiftIt/releases). ShiftIt 2.0.1 does not have the thirds and sixths yet.

## Installation

The builds here are not notarized, so Gatekeeper blocks a copy downloaded in a browser. Download with `gh release download -R videlov/ShiftIt` instead (add `v1.6.6-arm64` for 1.6.6), or run `xattr -dr com.apple.quarantine ShiftIt.app` after unzipping. Then move ShiftIt to /Applications, start it and switch it on in System Settings → Privacy & Security → Accessibility. APPLE-SILICON.md has the details.

## User guide

ShiftIt installs itself in the menu bar (optionally it can be completely hidden).
It provides a set of actions that manipulates windows positions and sizes.
Its menu lists the actions with their shortcuts:

<img src="docs/menu.png" width="254" alt="The ShiftIt menu"/>

Settings → Shortcuts lists them too. Click a shortcut to record a new one: Delete clears it, Esc keeps the old one, and a shortcut that two actions share is marked. The other tabs hold the remaining options.

<img src="docs/settings.png" width="420" alt="Settings, Shortcuts"/>

Normally, all Cocoa windows and X11 windows are supported.
Some applications might not work correctly or not at all.
There is a [list of known problems](https://github.com/fikovnik/ShiftIt/wiki/Application-Compatibility-Issues).
If you find any problem not mentioned there, please submit an issue.

## Requirements

* ShiftIt 2: macOS 26 or later on Apple silicon
* ShiftIt 1.6.6 ([v1.6.6-arm64](https://github.com/videlov/ShiftIt/releases/tag/v1.6.6-arm64)): macOS 14 or later on Apple silicon

## FAQ
##### How do I turn on/off windows cycling sizes with multiple hotkey presses?

If this feature is on, snapping to the left side of the screen (and top, bottom, and right sides) will resize the window to half of the screen.  If window is then snapped to the same side of the screen, it will resize to one third of the screen, and then two thirds of the screen.

If the feature is off, additional snappings will have no effect and the window will remain at half of the screen.

Settings → General has a switch for it. On the command line, to turn the feature on, run:
```
defaults write org.shiftitapp.ShiftIt multipleActionsCycleWindowSizes YES
```
To turn it off, run:
```
defaults write org.shiftitapp.ShiftIt multipleActionsCycleWindowSizes NO
```

##### I disabled the _Show Icon in Menu Bar_ in the preferences, how can I get it back?

Launch the application again. It opens Settings.

##### I pressed a shortcut, but nothing has happened, why?

While most of application windows should work well with ShiftIt, there are some exceptions (like the GTK+ OSX applications). There is a [list of known problems](https://github.com/fikovnik/ShiftIt/wiki/Application-Compatibility-Issues). If you find any problem not mentioned in the list, please raise an issue.

##### I pressed a shortcut, something happened, but not what I expected, why?

ShiftIt is based on a Cocoa Accessibility API and sometimes this API can be a bit [fragile](http://lists.apple.com/archives/accessibility-dev/2011/Aug/msg00031.html) and not do exactly what it should. In order to help to improve ShiftIt, please submit an issue every time you find some weird behavior. Before you do please consult the [list of known problems](https://github.com/fikovnik/ShiftIt/wiki/Application-Compatibility-Issues). Thanks!

##### How to repair Accessibility API permissions?

In _System Settings_ → _Privacy & Security_ → _Accessibility_, switch ShiftIt off and on again. If that does not help, select ShiftIt there and remove it with −, or run

```sh
tccutil reset Accessibility org.shiftitapp.ShiftIt
```

then start ShiftIt and switch it on again when it asks. A build signed ad hoc needs this after every update; the releases here are all signed with one certificate, so updating keeps the permission (see [APPLE-SILICON.md](APPLE-SILICON.md)).

## Alternatives

A highly recommended alternative to ShiftIt that can be implemented using [Hammerspoon](http://hammerspoon.org).

You can use the <img src="https://raw.githubusercontent.com/Hammerspoon/hammerspoon/master/Hammerspoon/Images.xcassets/AppIcon.appiconset/icon_16x16%402x.png" height="18" valign="middle" /> [ShiftIt Spoon](https://github.com/peterklijn/hammerspoon-shiftit) which implements the ShiftIt functionality in Hammerspoon.

Additionally there is a step-by-step guide to replicating ShiftIt's features using Hammerspoon yourself: https://github.com/fikovnik/ShiftIt/wiki/The-Hammerspoon-Alternative

## Development

Development happens on `master`. Any contribution is welcomed!

### Local build

`scripts/build-apple-silicon.sh` builds `._build/Release/ShiftIt.app`; [APPLE-SILICON.md](APPLE-SILICON.md) says what it needs and how it signs the app.

### Brew Cask

The Homebrew cask `shiftit` installs the original Intel build of 1.6.6, not a build from this repository.

### Making a release

1. Update the version in [ShiftIt/ShiftIt-Info.plist](ShiftIt/ShiftIt-Info.plist), under both `CFBundleShortVersionString` and `CFBundleVersion`.
2. Build with `scripts/build-apple-silicon.sh`, then zip the app: `ditto -c -k --keepParent ._build/Release/ShiftIt.app ._build/ShiftIt-<version>-arm64.zip`.
3. Tag the commit `v<version>`, push the tag, and create the release: `gh release create v<version> --verify-tag --latest --notes-file <notes> ._build/ShiftIt-<version>-arm64.zip`.

The original project's release script, `fabfile.py` (fabric and a Sparkle appcast), is still here but no longer used: Sparkle is removed.

Thanks [JetBrains](http://www.jetbrains.com/) for kindly supporting this open source project by providing [AppCode](http://www.jetbrains.com/objc/) IDE.
