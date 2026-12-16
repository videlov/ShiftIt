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

/// A shortcut as ShiftIt stores it in the user defaults: `<action>KeyCode` holds the virtual key
/// code (-1 for none) and `<action>Modifiers` the Cocoa modifier flags.
///
/// Shortcuts recorded by ShortcutRecorder 1.x can carry extra flags, such as the function-key
/// flag of the arrow keys. They are kept as stored, and ignored for display and comparison.
struct Shortcut: Equatable {
    static let modifierMask: NSEvent.ModifierFlags = [.control, .option, .shift, .command]
    static let none = Shortcut(keyCode: -1, modifiers: 0)

    var keyCode: Int
    var modifiers: UInt

    var isEmpty: Bool { keyCode < 0 }

    /// Control, Option, Shift and Command only.
    var flags: NSEvent.ModifierFlags {
        NSEvent.ModifierFlags(rawValue: modifiers).intersection(Self.modifierMask)
    }

    /// The same key and modifiers, whatever else the stored flags hold.
    func matches(_ other: Shortcut) -> Bool {
        !isEmpty && keyCode == other.keyCode && flags == other.flags
    }

    /// A global shortcut needs Command, Option or Control, unless it is a function key.
    var isUsable: Bool {
        !isEmpty && (!flags.isDisjoint(with: [.command, .option, .control]) || SIKeyboard.isFunctionKey(keyCode))
    }

    /// For example ⌃⌥⌘←.
    var displayString: String {
        SIKeyboard.symbols(for: flags) + SIKeyboard.displayName(forKeyCode: keyCode)
    }
}

/// Names and menu key equivalents for virtual key codes.
@objc(SIKeyboard)
final class SIKeyboard: NSObject {

    private static let functionKeys: [Int: (name: String, character: Int)] = [
        kVK_F1: ("F1", NSF1FunctionKey), kVK_F2: ("F2", NSF2FunctionKey),
        kVK_F3: ("F3", NSF3FunctionKey), kVK_F4: ("F4", NSF4FunctionKey),
        kVK_F5: ("F5", NSF5FunctionKey), kVK_F6: ("F6", NSF6FunctionKey),
        kVK_F7: ("F7", NSF7FunctionKey), kVK_F8: ("F8", NSF8FunctionKey),
        kVK_F9: ("F9", NSF9FunctionKey), kVK_F10: ("F10", NSF10FunctionKey),
        kVK_F11: ("F11", NSF11FunctionKey), kVK_F12: ("F12", NSF12FunctionKey),
        kVK_F13: ("F13", NSF13FunctionKey), kVK_F14: ("F14", NSF14FunctionKey),
        kVK_F15: ("F15", NSF15FunctionKey), kVK_F16: ("F16", NSF16FunctionKey),
        kVK_F17: ("F17", NSF17FunctionKey), kVK_F18: ("F18", NSF18FunctionKey),
        kVK_F19: ("F19", NSF19FunctionKey), kVK_F20: ("F20", NSF20FunctionKey),
    ]

    /// Keys without a character of their own: the glyph to show and the key equivalent that
    /// makes a menu draw the same glyph.
    private static let specialKeys: [Int: (name: String, character: Int)] = [
        kVK_LeftArrow: ("←", NSLeftArrowFunctionKey),
        kVK_RightArrow: ("→", NSRightArrowFunctionKey),
        kVK_UpArrow: ("↑", NSUpArrowFunctionKey),
        kVK_DownArrow: ("↓", NSDownArrowFunctionKey),
        kVK_Home: ("↖", NSHomeFunctionKey),
        kVK_End: ("↘", NSEndFunctionKey),
        kVK_PageUp: ("⇞", NSPageUpFunctionKey),
        kVK_PageDown: ("⇟", NSPageDownFunctionKey),
        kVK_ForwardDelete: ("⌦", NSDeleteFunctionKey),
        kVK_Help: ("?⃝", NSHelpFunctionKey),
        kVK_ANSI_KeypadClear: ("⌧", NSClearLineFunctionKey),
        kVK_Delete: ("⌫", NSBackspaceCharacter),
        kVK_Return: ("↩", NSCarriageReturnCharacter),
        kVK_ANSI_KeypadEnter: ("⌅", NSEnterCharacter),
        kVK_Tab: ("⇥", NSTabCharacter),
        kVK_Escape: ("⎋", 0x1B),
    ]

    private static let keypadKeys: Set<Int> = [
        kVK_ANSI_Keypad0, kVK_ANSI_Keypad1, kVK_ANSI_Keypad2, kVK_ANSI_Keypad3, kVK_ANSI_Keypad4,
        kVK_ANSI_Keypad5, kVK_ANSI_Keypad6, kVK_ANSI_Keypad7, kVK_ANSI_Keypad8, kVK_ANSI_Keypad9,
        kVK_ANSI_KeypadDecimal, kVK_ANSI_KeypadMultiply, kVK_ANSI_KeypadPlus, kVK_ANSI_KeypadDivide,
        kVK_ANSI_KeypadMinus, kVK_ANSI_KeypadEquals,
    ]

    static func isFunctionKey(_ keyCode: Int) -> Bool {
        functionKeys[keyCode] != nil
    }

    /// ⌃⌥⇧⌘, in the order macOS shows them.
    static func symbols(for flags: NSEvent.ModifierFlags) -> String {
        var result = ""
        if flags.contains(.control) { result += "⌃" }
        if flags.contains(.option) { result += "⌥" }
        if flags.contains(.shift) { result += "⇧" }
        if flags.contains(.command) { result += "⌘" }
        return result
    }

    /// The key as the shortcut fields show it: ←, F5, Space, M.
    @objc static func displayName(forKeyCode keyCode: Int) -> String {
        if let key = functionKeys[keyCode] ?? specialKeys[keyCode] {
            return key.name
        }
        if keyCode == kVK_Space {
            return NSLocalizedString("Space", comment: "The space bar in a keyboard shortcut")
        }
        let name = character(forKeyCode: keyCode)?.uppercased() ?? "#\(keyCode)"
        if keypadKeys.contains(keyCode) {
            return String(format: NSLocalizedString("Keypad %@", comment: "A key on the numeric keypad"), name)
        }
        return name
    }

    /// The key equivalent of a menu item that shows this key, or "" if there is none.
    @objc static func keyEquivalent(forKeyCode keyCode: Int) -> String {
        if let key = functionKeys[keyCode] ?? specialKeys[keyCode],
           let scalar = Unicode.Scalar(key.character) {
            return String(Character(scalar))
        }
        if keyCode == kVK_Space {
            return " "
        }
        return character(forKeyCode: keyCode)?.lowercased() ?? ""
    }

    /// What the key types without modifiers in the current keyboard layout. A layout that cannot
    /// type ASCII, such as Bulgarian or Japanese, is replaced by its ASCII-capable layout, as
    /// macOS does for shortcuts.
    private static func character(forKeyCode keyCode: Int) -> String? {
        guard keyCode >= 0, keyCode <= Int(UInt16.max),
              let source = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue(),
              let property = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData)
        else { return nil }

        let layoutData = Unmanaged<CFData>.fromOpaque(property).takeUnretainedValue() as Data
        var deadKeyState: UInt32 = 0
        var characters = [UniChar](repeating: 0, count: 4)
        var length = 0
        let status = layoutData.withUnsafeBytes { buffer -> OSStatus in
            guard let layout = buffer.bindMemory(to: UCKeyboardLayout.self).baseAddress else {
                return OSStatus(paramErr)
            }
            return UCKeyTranslate(layout, UInt16(keyCode), UInt16(kUCKeyActionDisplay), 0,
                                  UInt32(LMGetKbdType()), OptionBits(kUCKeyTranslateNoDeadKeysMask),
                                  &deadKeyState, characters.count, &length, &characters)
        }
        guard status == noErr, length > 0 else { return nil }

        let string = String(utf16CodeUnits: characters, count: length)
        return string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : string
    }
}
