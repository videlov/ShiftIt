/*
 ShiftIt: Window Organizer for OSX

 This program is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 This program is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with this program.  If not, see <http://www.gnu.org/licenses/>.

 */

import AppKit
import Carbon.HIToolbox
import Combine
import ServiceManagement

/// A ShiftIt action as the status menu and the Settings window show it.
struct ShiftItActionInfo: Identifiable, Hashable {
    /// The action identifier, also the prefix of its user defaults keys (leftKeyCode, leftModifiers).
    let id: String
    /// The label key in Localizable.strings, the same as the menu's.
    let labelKey: String
    /// The SF Symbol shown next to the action in the menu and in Settings.
    let symbol: String

    var label: String { Bundle.main.localizedString(forKey: labelKey, value: nil, table: nil) }
}

struct ShiftItActionGroup: Identifiable {
    let title: String
    let actions: [ShiftItActionInfo]

    var id: String { title }
}

enum ShiftItActions {
    static let groups: [ShiftItActionGroup] = [
        ShiftItActionGroup(title: NSLocalizedString("Halves", comment: "Shortcuts section"), actions: [
            ShiftItActionInfo(id: "left", labelKey: "Left", symbol: "rectangle.lefthalf.inset.filled"),
            ShiftItActionInfo(id: "right", labelKey: "Right", symbol: "rectangle.righthalf.inset.filled"),
            ShiftItActionInfo(id: "top", labelKey: "Top", symbol: "rectangle.tophalf.inset.filled"),
            ShiftItActionInfo(id: "bottom", labelKey: "Bottom", symbol: "rectangle.bottomhalf.inset.filled"),
        ]),
        ShiftItActionGroup(title: NSLocalizedString("Corners", comment: "Shortcuts section"), actions: [
            ShiftItActionInfo(id: "tl", labelKey: "Top Left", symbol: "rectangle.inset.topleft.filled"),
            ShiftItActionInfo(id: "tr", labelKey: "Top Right", symbol: "rectangle.inset.topright.filled"),
            ShiftItActionInfo(id: "bl", labelKey: "Bottom Left", symbol: "rectangle.inset.bottomleft.filled"),
            ShiftItActionInfo(id: "br", labelKey: "Bottom Right", symbol: "rectangle.inset.bottomright.filled"),
        ]),
        ShiftItActionGroup(title: NSLocalizedString("Thirds", comment: "Shortcuts section"), actions: [
            ShiftItActionInfo(id: "lt", labelKey: "Left Third", symbol: "rectangle.leftthird.inset.filled"),
            ShiftItActionInfo(id: "ct", labelKey: "Center Third", symbol: "shiftit.third.center"),
            ShiftItActionInfo(id: "rt", labelKey: "Right Third", symbol: "rectangle.rightthird.inset.filled"),
        ]),
        ShiftItActionGroup(title: NSLocalizedString("Sixths", comment: "Shortcuts section"), actions: [
            ShiftItActionInfo(id: "ltt", labelKey: "Top Left Sixth", symbol: "shiftit.sixth.left.top"),
            ShiftItActionInfo(id: "ctt", labelKey: "Top Center Sixth", symbol: "shiftit.sixth.center.top"),
            ShiftItActionInfo(id: "rtt", labelKey: "Top Right Sixth", symbol: "shiftit.sixth.right.top"),
            ShiftItActionInfo(id: "ltb", labelKey: "Bottom Left Sixth", symbol: "shiftit.sixth.left.bottom"),
            ShiftItActionInfo(id: "ctb", labelKey: "Bottom Center Sixth", symbol: "shiftit.sixth.center.bottom"),
            ShiftItActionInfo(id: "rtb", labelKey: "Bottom Right Sixth", symbol: "shiftit.sixth.right.bottom"),
        ]),
        ShiftItActionGroup(title: NSLocalizedString("Window", comment: "Shortcuts section"), actions: [
            ShiftItActionInfo(id: "center", labelKey: "Center", symbol: "rectangle.center.inset.filled"),
            ShiftItActionInfo(id: "zoom", labelKey: "Zoom",
                              symbol: "arrow.up.backward.and.arrow.down.forward.rectangle"),
            ShiftItActionInfo(id: "maximize", labelKey: "Maximize", symbol: "rectangle.inset.filled"),
            ShiftItActionInfo(id: "fullScreen", labelKey: "Toggle Full Screen",
                              symbol: "arrow.up.left.and.arrow.down.right"),
        ]),
        ShiftItActionGroup(title: NSLocalizedString("Size", comment: "Shortcuts section"), actions: [
            ShiftItActionInfo(id: "increase", labelKey: "Make Larger", symbol: "square.resize.up"),
            ShiftItActionInfo(id: "reduce", labelKey: "Make Smaller", symbol: "square.resize.down"),
        ]),
        ShiftItActionGroup(title: NSLocalizedString("Displays", comment: "Shortcuts section"), actions: [
            ShiftItActionInfo(id: "nextscreen", labelKey: "Next Display",
                              symbol: "rectangle.trailinghalf.inset.filled.arrow.trailing"),
            ShiftItActionInfo(id: "previousscreen", labelKey: "Previous Display",
                              symbol: "rectangle.leadinghalf.inset.filled.arrow.leading"),
        ]),
    ]

    static let all: [ShiftItActionInfo] = groups.flatMap(\.actions)
}

/// The menu bar icon and the SF Symbols of the status menu, for the Objective-C part of ShiftIt.
@objc(SIMenuSymbols)
final class SIMenuSymbols: NSObject {
    /// The menu bar icon: the gear shift pattern ShiftIt's icon has always shown, on a rounded plate.
    /// It is drawn, because the SF Symbol `gearshift.layout.sixspeed` stands taller than the other
    /// menu bar icons. As a template image it takes the menu bar's colour.
    @objc static func menuBarImage() -> NSImage {
        let image = NSImage(size: NSSize(width: 22, height: 15), flipped: false) { rect in
            NSColor.black.set()
            let plate = NSBezierPath(roundedRect: rect.insetBy(dx: 0.75, dy: 0.75), xRadius: 4, yRadius: 4)
            plate.lineWidth = 1.5
            plate.stroke()

            // three gates joined by a bar across the middle
            let gates = rect.insetBy(dx: 5, dy: 3.75)
            let line: CGFloat = 1.5
            let left = gates.minX + line / 2, right = gates.maxX - line / 2
            let bottom = gates.minY + line / 2, top = gates.maxY - line / 2
            let pattern = NSBezierPath()
            pattern.lineWidth = line
            pattern.lineCapStyle = .round
            for x in [left, (left + right) / 2, right] {
                pattern.move(to: NSPoint(x: x, y: bottom))
                pattern.line(to: NSPoint(x: x, y: top))
            }
            pattern.move(to: NSPoint(x: left, y: gates.midY))
            pattern.line(to: NSPoint(x: right, y: gates.midY))
            pattern.stroke()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "ShiftIt"
        return image
    }
    @objc static let settings = "gearshape"
    @objc static let quit = "power"

    @objc static func symbol(forAction identifier: String) -> String? {
        ShiftItActions.all.first { $0.id == identifier }?.symbol
    }

    /// The icons SF Symbols lacks, under the names the action list gives them: the middle third and
    /// the sixths, as one of three columns and one of two rows (0 is the top; nil, the whole column).
    private static let drawnCells: [String: (column: Int, row: Int?)] = [
        "shiftit.third.center": (1, nil),
        "shiftit.sixth.left.top": (0, 0), "shiftit.sixth.left.bottom": (0, 1),
        "shiftit.sixth.center.top": (1, 0), "shiftit.sixth.center.bottom": (1, 1),
        "shiftit.sixth.right.top": (2, 0), "shiftit.sixth.right.bottom": (2, 1),
    ]

    /// Where each column starts and ends, in fractions of the symbol's width: the outer ones where
    /// `rectangle.leftthird.inset.filled` and `rectangle.rightthird.inset.filled` end, the middle one
    /// where Apple's `inset.filled.leftthird.middlethird.rightthird.rectangle` has it (macOS 27).
    private static let columns: [(start: CGFloat, end: CGFloat)] = [(0, 0.352), (0.413, 0.584), (0.648, 1)]

    /// The icon of an action in the status menu: its SF Symbol, or the one drawn for it.
    @objc static func image(forAction identifier: String) -> NSImage? {
        symbol(forAction: identifier).flatMap {
            drawnImage($0) ?? NSImage(systemSymbolName: $0, accessibilityDescription: nil)
        }
    }

    /// The icon for a name in `drawnCells`: the system's `rectangle` with one cell of
    /// `rectangle.inset.filled` in it, so that it matches the SF Symbols next to it. On the outer
    /// sides the cell reaches the edge of the image, so it keeps the symbol's rounded corners there.
    static func drawnImage(_ symbol: String) -> NSImage? {
        guard let cell = drawnCells[symbol],
              let outline = NSImage(systemSymbolName: "rectangle", accessibilityDescription: nil),
              let filled = NSImage(systemSymbolName: "rectangle.inset.filled", accessibilityDescription: nil)
        else { return nil }

        let x = columns[cell.column]
        // the image is not flipped, so the top row is the upper half
        let y: (start: CGFloat, end: CGFloat) = cell.row == 0 ? (0.5, 1) : cell.row == 1 ? (0, 0.5) : (0, 1)
        let image = NSImage(size: filled.size, flipped: false) { rect in
            outline.draw(in: rect)
            NSGraphicsContext.saveGraphicsState()
            NSBezierPath.clip(NSRect(x: rect.minX + x.start * rect.width, y: rect.minY + y.start * rect.height,
                                     width: (x.end - x.start) * rect.width, height: (y.end - y.start) * rect.height))
            // copied, not drawn over: the outline inside the cell is the same and stays as thin
            filled.draw(in: rect, from: .zero, operation: .copy, fraction: 1)
            NSGraphicsContext.restoreGraphicsState()
            return true
        }
        image.isTemplate = true
        return image
    }
}

/// The shortcuts in the Settings window, and the recording of a new one.
///
/// Shortcuts are read from the user defaults. A change is posted as kHotKeyChangedNotification,
/// as the old Preferences window did: the app delegate registers the hot key, updates the status
/// menu and saves the shortcut under the same user defaults keys.
@MainActor
final class SettingsModel: ObservableObject {
    @Published private(set) var shortcuts: [String: Shortcut] = [:]
    /// The action whose shortcut is being recorded.
    @Published private(set) var recordingAction: String?
    /// The modifiers held down while recording.
    @Published private(set) var recordingFlags: NSEvent.ModifierFlags = []
    /// Set for a moment after a key without Command, Option or Control was typed.
    @Published private(set) var rejectedAction: String?
    /// ShiftIt's own login item: on, off, or waiting for the user's approval in System Settings.
    @Published private(set) var loginItemStatus = SMAppService.mainApp.status

    /// Open at login: on while ShiftIt is its own login item, or while macOS waits for the user's approval.
    var opensAtLogin: Bool {
        loginItemStatus == .enabled || loginItemStatus == .requiresApproval
    }

    private var eventMonitor: Any?
    private var hotKeyModeToken: UnsafeMutableRawPointer?
    /// A click ends the recording before the field's button sees it; this keeps that click from
    /// starting the same recording again.
    private var stoppedByClick: (action: String, time: TimeInterval)?

    init() {
        reload()
    }

    func reload() {
        loginItemStatus = SMAppService.mainApp.status
        let defaults = UserDefaults.standard
        var loaded: [String: Shortcut] = [:]
        for action in ShiftItActions.all {
            // a missing key code means no shortcut (integer(forKey:) would give 0, the A key)
            let keyCode = (defaults.object(forKey: action.id + "KeyCode") as? NSNumber)?.intValue ?? -1
            loaded[action.id] = Shortcut(
                keyCode: keyCode,
                modifiers: UInt(truncatingIfNeeded: defaults.integer(forKey: action.id + "Modifiers")))
        }
        shortcuts = loaded
    }

    func shortcut(for action: ShiftItActionInfo) -> Shortcut {
        shortcuts[action.id] ?? .none
    }

    /// The other actions with the same shortcut.
    func conflicts(for action: ShiftItActionInfo) -> [ShiftItActionInfo] {
        let shortcut = shortcut(for: action)
        guard !shortcut.isEmpty else { return [] }
        return ShiftItActions.all.filter { $0.id != action.id && self.shortcut(for: $0).matches(shortcut) }
    }

    func set(_ shortcut: Shortcut, for actionID: String) {
        shortcuts[actionID] = shortcut
        NotificationCenter.default.post(
            name: .hotKeyChanged, object: nil,
            userInfo: [
                kActionIdentifierKey: actionID,
                kHotKeyKeyCodeKey: NSNumber(value: shortcut.keyCode),
                kHotKeyModifiersKey: NSNumber(value: shortcut.modifiers),
            ])
    }

    func restoreDefaultShortcuts() {
        stopRecording()
        guard let url = Bundle.main.url(forResource: kShiftItUserDefaults, withExtension: "plist"),
              let defaults = NSDictionary(contentsOf: url) as? [String: Any]
        else { return }

        for action in ShiftItActions.all {
            let keyCode = (defaults[action.id + "KeyCode"] as? NSNumber)?.intValue ?? -1
            let modifiers = (defaults[action.id + "Modifiers"] as? NSNumber)?.uintValue ?? 0
            set(Shortcut(keyCode: keyCode, modifiers: modifiers), for: action.id)
        }
    }

    // MARK: Recording

    func toggleRecording(_ actionID: String) {
        if let stopped = stoppedByClick, stopped.action == actionID,
           ProcessInfo.processInfo.systemUptime - stopped.time < 1 {
            stoppedByClick = nil
            return
        }
        stoppedByClick = nil

        if recordingAction == actionID {
            stopRecording()
        } else {
            startRecording(actionID)
        }
    }

    func startRecording(_ actionID: String) {
        stopRecording()

        recordingAction = actionID
        recordingFlags = []
        // Turn off all hot keys while recording, ShiftIt's own and the system's, so that a
        // shortcut already in use reaches the field (as ShortcutRecorder did).
        hotKeyModeToken = PushSymbolicHotKeyMode(OptionBits(kHIHotKeyModeAllDisabled))
        NotificationCenter.default.post(name: .didStartEditingHotKeysPref, object: nil)

        eventMonitor = NSEvent.addLocalMonitorForEvents(
            matching: [.keyDown, .flagsChanged, .leftMouseDown, .rightMouseDown]
        ) { [weak self] event in
            // local monitors run on the main thread
            let consumed = MainActor.assumeIsolated { self?.consume(event) ?? false }
            return consumed ? nil : event
        }
    }

    func setOpensAtLogin(_ enabled: Bool) {
        LoginItem.setEnabled(enabled)
        loginItemStatus = SMAppService.mainApp.status
    }

    func stopRecording() {
        guard recordingAction != nil else { return }

        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
        eventMonitor = nil
        if let hotKeyModeToken {
            PopSymbolicHotKeyMode(hotKeyModeToken)
        }
        hotKeyModeToken = nil
        recordingAction = nil
        recordingFlags = []
        NotificationCenter.default.post(name: .didFinishEditingHotKeysPref, object: nil)
    }

    /// Handles an event while recording; true if it must not reach the window.
    private func consume(_ event: NSEvent) -> Bool {
        guard let actionID = recordingAction else { return false }

        switch event.type {
        case .flagsChanged:
            recordingFlags = event.modifierFlags.intersection(Shortcut.modifierMask)
            return true

        case .leftMouseDown, .rightMouseDown:
            stoppedByClick = (actionID, ProcessInfo.processInfo.systemUptime)
            stopRecording()
            return false

        case .keyDown:
            let flags = event.modifierFlags.intersection(Shortcut.modifierMask)
            let keyCode = Int(event.keyCode)

            if flags.isEmpty && keyCode == kVK_Escape {
                stopRecording()
            } else if flags.isEmpty && (keyCode == kVK_Delete || keyCode == kVK_ForwardDelete) {
                set(.none, for: actionID)
                stopRecording()
            } else {
                let shortcut = Shortcut(keyCode: keyCode, modifiers: UInt(flags.rawValue))
                if shortcut.isUsable {
                    set(shortcut, for: actionID)
                    stopRecording()
                } else {
                    reject(actionID)
                }
            }
            return true

        default:
            return false
        }
    }

    private func reject(_ actionID: String) {
        NSSound.beep()
        rejectedAction = actionID
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(1.6))
            if self?.rejectedAction == actionID {
                self?.rejectedAction = nil
            }
        }
    }
}

/// Open at login, as a login item of the app itself (System Settings → General → Login Items & Extensions).
@objc(SILoginItem)
final class LoginItem: NSObject {
    /// Also on while the user switched ShiftIt off in System Settings and macOS waits for their approval.
    @objc static var isEnabled: Bool {
        let status = SMAppService.mainApp.status
        return status == .enabled || status == .requiresApproval
    }

    @discardableResult
    @objc static func setEnabled(_ enabled: Bool) -> Bool {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            return true
        } catch {
            NSLog("ShiftIt: could not %@ the login item: %@", enabled ? "add" : "remove", error.localizedDescription)
            return false
        }
    }
}
