# Changelog

## 2.1.2 (2026-12-18)

### Fixed

- **X11 apps:** ShiftIt no longer crashes when it can't reach the display of XQuartz, as when it started after XQuartz was installed but before you logged out and in again. And its X11 driver now takes only the windows of XQuartz. Before, it also tried other apps' windows that the Accessibility driver couldn't find, and connecting to the display for them could start XQuartz.

## 2.1.1 (2026-12-18)

### Changed

- **Open at login:** while macOS waits for you to allow ShiftIt's login item, Settings → General says where: System Settings → General → Login Items & Extensions. The note on the hidden icon makes room for it, so the page keeps its height.

## 2.1.0 (2026-12-18)

### New

- **Thirds and sixths:** nine actions for wide displays. A third fills the left, center or right third of the screen, and a sixth the top or bottom half of a third. Their default shortcuts are ⌃⌥⌘ with Q W E for the thirds, U I O for the top sixths and J K L for the bottom ones, laid out on the keyboard as on the screen. The menu and Settings → Shortcuts list them under Thirds and Sixths. They come from the original project's `master` (2020), which never released them.

### Changed

- **Open at login** makes ShiftIt its own login item, which System Settings → General → Login Items lists. ShiftIt 1 and 2.0 used the older list of login items; the first start of this version moves the setting over.
- The question at the first start is "Open ShiftIt at login?", with the buttons Open at Login and Not Now.
- Clearer names: the sixths are Top Left Sixth and so on, listed by rows. Toggle Zoom is Zoom, Increase and Reduce are Make Larger and Make Smaller, and Next Screen and Previous Screen are Next Display and Previous Display. The shortcuts stay as they were.
- The Settings window closes when you switch to another app. ShiftIt has no Dock icon, so a Settings window behind other windows was hard to find. Choose Settings… in the menu to open it again.
- The dialog that asks for the Accessibility permission names the place for it on current macOS, System Settings → Privacy & Security → Accessibility, and its Open System Settings button opens that list. It no longer uses Apple Events for this, which macOS would ask another permission for, and it no longer shows a screenshot of OS X 10.9.
- Japanese names for the thirds, the sixths and the renamed actions, and the new texts in Japanese.

### Fixed

- **Zoom** zooms the window, as Window → Zoom does in its app: usually to the size that fits the content, and back. Since OS X 10.10 it took most windows full screen instead, like Toggle Full Screen, because it pressed the window's green button.
- Settings → General and Anchors fit their window again. General scrolled while the menu bar icon was hidden, which pushed ShiftIt on GitHub and Quit ShiftIt out of view; its note on how to show Settings without the icon is now always there. Anchors scrolled by a few points.

### Removed

- The usage statistics. ShiftIt counted how often each action ran, for the update checks of Sparkle, which ShiftIt 2 doesn't have. The file that an earlier version wrote, `~/Library/Application Support/ShiftIt/usage-statistics.plist`, stays; you can delete it.

## 2.0.1 (2026-12-15)

- **GitHub link:** Settings → General links to this repository instead of the original project.
- **Signed with a certificate:** 2.0.1, and the 2.0.0 download since that day, are signed with the self-signed certificate "Local Code Signing" instead of ad hoc. Updates signed with it keep the Accessibility permission.

## 2.0.0 (2026-12-15)

The first release of ShiftIt 2: ShiftIt 1.6.6 redesigned in Liquid Glass and built natively for Apple silicon, for macOS 26 and later.

### New

- **Menu bar:** the shift pattern on a rounded plate, and an SF Symbol for each action in the menu. Preferences is now Settings….
- **Settings:** a SwiftUI window with the tabs General, Shortcuts, Resize, Anchors and Advanced. Settings and shortcuts carry over from ShiftIt 1. A shortcut field records the next key combination: Delete removes the shortcut, Esc keeps it, and two actions with the same shortcut are marked. General has a switch for the setting that ShiftIt 1 hid: pressing Left, Right, Top or Bottom again goes through half, a third and two thirds of the screen.
- **App icon:** the menu bar icon scaled up, as a Liquid Glass icon.

### Fixed

- **Open at login** showed off whenever another login item came first in the list.

### Removed

- ShortcutRecorder: the Settings window records shortcuts itself.
- The checkbox for including drawers, which nothing read, and Report Issue.

Also has the changes of 1.6.6-arm64.

## 1.6.6-arm64 (2026-12-15)

ShiftIt 1.6.6 as it was, built natively for Apple silicon, for macOS 14 and later, from the branch `apple-silicon`. The original 1.6.6 is for Intel only: it runs under Rosetta, and macOS 27 warns that it won't open in macOS 28.

- The shortcuts work in a native build: their handler was called through `objc_msgSend` without a cast, which fails on Apple silicon.
- Sparkle is removed, and with it Check for Updates. The bundled Sparkle was for Intel only, and its update feed, from the original project, ends at 1.6.6. ShiftIt doesn't update itself: install a newer release instead.

The releases of the original project, up to 1.6.6 in 2018, are at [fikovnik/ShiftIt](https://github.com/fikovnik/ShiftIt/releases).
