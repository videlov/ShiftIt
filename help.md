# ShiftIt Help

This help is for ShiftIt 2, the Liquid Glass version of ShiftIt for macOS 26 and later on Apple silicon.

## Basics

ShiftIt moves and resizes the front window when you press one of its shortcuts or choose an action in its menu. It uses the part of the screen that windows can use, without the menu bar and the Dock, on the display that the window is on.

ShiftIt needs the Accessibility permission to move windows. If it doesn't have it, it asks when it starts: switch ShiftIt on in System Settings → Privacy & Security → Accessibility, then click Check Again. At its first start, ShiftIt also asks whether it should open at login, because its shortcuts work only while it runs.

## The menu

Click the shift pattern in the menu bar to open ShiftIt's menu. It lists every action with its shortcut: choose one to apply it to the front window. Settings… opens the Settings window, and Quit ShiftIt quits it, which also stops the shortcuts.

<img src="docs/menu.png" width="309" alt="The ShiftIt menu: the halves, the corners, the thirds, the sixths, Center, Zoom, Maximize, Toggle Full Screen, Make Larger, Make Smaller, Next Display and Previous Display with their shortcuts, then Settings… and Quit ShiftIt"/>

## Actions

Each action has a default shortcut with ⌃⌥⌘. You can change them in Settings → Shortcuts.

### Halves

| Action | Shortcut | The window fills |
| --- | --- | --- |
| Left | ⌃⌥⌘← | the left half of the screen |
| Right | ⌃⌥⌘→ | the right half |
| Top | ⌃⌥⌘↑ | the top half |
| Bottom | ⌃⌥⌘↓ | the bottom half |

With Cycle sizes when repeating an action on (Settings → General), pressing the same shortcut again makes the window a third of the screen, once more two thirds, and then half again.

### Corners

| Action | Shortcut | The window fills |
| --- | --- | --- |
| Top Left | ⌃⌥⌘1 | the top left quarter of the screen |
| Top Right | ⌃⌥⌘2 | the top right quarter |
| Bottom Left | ⌃⌥⌘3 | the bottom left quarter |
| Bottom Right | ⌃⌥⌘4 | the bottom right quarter |

### Thirds

| Action | Shortcut | The window fills |
| --- | --- | --- |
| Left Third | ⌃⌥⌘Q | the left third of the screen, from top to bottom |
| Center Third | ⌃⌥⌘W | the middle third |
| Right Third | ⌃⌥⌘E | the right third |

### Sixths

A sixth is the top or the bottom half of a third. The shortcuts lie on the keyboard as the sixths lie on the screen: U I O for the top row, J K L for the bottom row.

| Action | Shortcut | The window fills |
| --- | --- | --- |
| Top Left Sixth | ⌃⌥⌘U | the top half of the left third |
| Top Center Sixth | ⌃⌥⌘I | the top half of the middle third |
| Top Right Sixth | ⌃⌥⌘O | the top half of the right third |
| Bottom Left Sixth | ⌃⌥⌘J | the bottom half of the left third |
| Bottom Center Sixth | ⌃⌥⌘K | the bottom half of the middle third |
| Bottom Right Sixth | ⌃⌥⌘L | the bottom half of the right third |

### Window

| Action | Shortcut | What it does |
| --- | --- | --- |
| Center | ⌃⌥⌘C | Moves the window to the middle of the screen, at the same size. |
| Zoom | ⌃⌥⌘Z | The app's own Zoom, as in its Window menu: usually the size that fits the content, and back again. |
| Maximize | ⌃⌥⌘M | The window fills the screen, without full screen. |
| Toggle Full Screen | ⌃⌥⌘F | The window enters full screen, in a space of its own, or leaves it. |

### Size

| Action | Shortcut | What it does |
| --- | --- | --- |
| Make Larger | ⌃⌥⌘= | Makes the window larger by one step. |
| Make Smaller | ⌃⌥⌘− | Makes the window smaller by one step. |

Settings → Resize sets the step. A window that touches an edge of the screen stays at that edge: it grows and shrinks on the other sides.

### Displays

| Action | Shortcut | What it does |
| --- | --- | --- |
| Next Display | ⌃⌥⌘N | Moves the window to the next display, at the same place and size relative to the screen. |
| Previous Display | ⌃⌥⌘P | Moves the window to the previous display in the same way. |

A window in full screen doesn't move to another display: leave full screen first.

## Settings

Choose Settings… in the menu, or open ShiftIt again, for example in the Finder. The window closes when you switch to another app.

### General

<img src="docs/settings-general.png" width="652" alt="Settings, General: ShiftIt's icon and version, Open at login, Show in menu bar with a note on how to show Settings while the icon is hidden, Cycle sizes when repeating an action, ShiftIt on GitHub and Quit ShiftIt"/>

- **Open at login:** opens ShiftIt when you log in, so that its shortcuts work. System Settings → General → Login Items & Extensions lists it as ShiftIt. While macOS waits for you to allow it there, the note under the switch says so.
- **Show in menu bar:** shows ShiftIt's icon and its menu in the menu bar. While the icon is hidden, the shortcuts still work, and opening ShiftIt again, for example in the Finder, shows Settings.
- **Cycle sizes when repeating an action:** pressing the shortcut for Left, Right, Top or Bottom again switches the window between half, a third and two thirds of the screen.
- **ShiftIt on GitHub** opens this project's page, and **Quit ShiftIt** quits ShiftIt.

### Shortcuts

<img src="docs/settings-shortcuts.png" width="652" alt="Settings, Shortcuts: the actions in groups, each with its shortcut"/>

Every action with its shortcut, in the groups of the menu. The page scrolls: Restore Defaults… is at its end.

- To change a shortcut, click it and type the new one. A shortcut needs ⌘, ⌥ or ⌃, unless its key is a function key such as F5. While you type it, all other shortcuts are off, ShiftIt's and those of macOS, so that keys already in use reach the field.
- Delete removes the shortcut, and Esc keeps the old one. The small x next to a shortcut also removes it.
- A warning triangle marks two actions with the same shortcut. Point at it to see the other action.
- **Restore Defaults…** gives every action back its default shortcut, after you confirm.

### Resize

<img src="docs/settings-resize.png" width="652" alt="Settings, Resize: the step of Make Larger and Make Smaller, as a percent of the screen"/>

How much Make Larger and Make Smaller change the size of the window each time:

- **Fixed size:** a width and a height in pixels.
- **Percent of the window:** a share of the window's size.
- **Percent of the screen:** a share of the screen's size, 6.25 % at first.

### Anchors

<img src="docs/settings-anchors.png" width="652" alt="Settings, Anchors: Anchor windows to the screen edges, and the margins with a drawing of them"/>

Some apps, such as Terminal, change the size of their windows only in steps, so a window can end a few pixels short of the screen's edge.

- **Anchor windows to the screen edges:** after each action, a window that ends within the margins of an edge is moved onto that edge.
- **Margins:** top, left, bottom and right, 0 to 100 pixels each. The drawing shows them to scale.

### Advanced

<img src="docs/settings-advanced.png" width="652" alt="Settings, Advanced: Write a debug log, the log file and Show in Finder"/>

- **Write a debug log:** ShiftIt writes what it does to a file in your temporary folder, until you turn this off or quit ShiftIt. **Show in Finder** shows the file. If ShiftIt misbehaves, turn this on, repeat what went wrong and attach the file to your report.

## When something doesn't work

- **A shortcut does nothing:** ShiftIt may not have the Accessibility permission: switch it on in System Settings → Privacy & Security → Accessibility. Another app may use the same keys: choose another shortcut in Settings → Shortcuts. And some apps don't let other apps move their windows.
- **macOS says ShiftIt can't be opened:** Apple hasn't notarized this build. Run `xattr -dr com.apple.quarantine /Applications/ShiftIt.app` in Terminal.
- **ShiftIt asks for the Accessibility permission again after an update:** the old permission belongs to a build with another signature. Run `tccutil reset Accessibility org.shiftitapp.ShiftIt` in Terminal, open ShiftIt and switch it on again.
- **The menu bar icon is missing:** Show in menu bar may be off. Open ShiftIt again, for example in the Finder, and turn it on in Settings → General.
- **A window stops a few pixels short of the screen's edge:** turn on Anchor windows to the screen edges in Settings → Anchors.
- **Something else:** please [open an issue](https://github.com/videlov/ShiftIt/issues), with a debug log from Settings → Advanced.
