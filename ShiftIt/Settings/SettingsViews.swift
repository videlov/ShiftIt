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
import SwiftUI

// The pages of the Settings window. Each setting reads and writes the user defaults key that
// ShiftIt has always used, so existing settings carry over.

enum SettingsPage: String, CaseIterable {
    case general, shortcuts, resize, anchors, advanced

    static let width: CGFloat = 540

    var title: String {
        switch self {
        case .general: NSLocalizedString("General", comment: "Settings tab")
        case .shortcuts: NSLocalizedString("Shortcuts", comment: "Settings tab")
        case .resize: NSLocalizedString("Resize", comment: "Settings tab")
        case .anchors: NSLocalizedString("Anchors", comment: "Settings tab")
        case .advanced: NSLocalizedString("Advanced", comment: "Settings tab")
        }
    }

    var symbol: String {
        switch self {
        case .general: "gearshape"
        case .shortcuts: "keyboard"
        case .resize: "square.resize"
        case .anchors: "square.dashed.inset.filled"
        case .advanced: "wrench.and.screwdriver"
        }
    }

    var height: CGFloat {
        switch self {
        case .general: 427
        case .shortcuts: 600
        case .resize: 215
        case .anchors: 536
        case .advanced: 160
        }
    }

    @MainActor @ViewBuilder
    var content: some View {
        switch self {
        case .general: GeneralPage()
        case .shortcuts: ShortcutsPage()
        case .resize: ResizePage()
        case .anchors: AnchorsPage()
        case .advanced: AdvancedPage()
        }
    }
}

// MARK: - General

private struct GeneralPage: View {
    @AppStorage("shiftItshowMenu") private var showsMenuBarIcon = true
    @AppStorage("multipleActionsCycleWindowSizes") private var cyclesSizes = false
    @EnvironmentObject private var model: SettingsModel

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 16) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 64, height: 64)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(verbatim: "ShiftIt")
                            .font(.title2.weight(.semibold))
                        Text("Move and resize windows with keyboard shortcuts.")
                            .foregroundStyle(.secondary)
                        Text("Version \(version)")
                            .font(.callout)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(.vertical, 6)
            }

            Section {
                Toggle("Open at login", isOn: Binding(
                    get: { model.opensAtLogin },
                    set: { model.setOpensAtLogin($0) }))
                Toggle("Show in menu bar", isOn: $showsMenuBarIcon)
            } footer: {
                // always one line, so that the page keeps its height: the icon note says how to get back
                // before the icon goes, unless macOS waits for the user's approval of the login item
                if model.loginItemStatus == .requiresApproval {
                    Text("Allow ShiftIt in System Settings → General → Login Items & Extensions.")
                        .formFooter()
                } else {
                    Text("While the icon is hidden, open ShiftIt again in the Finder to show this window.")
                        .formFooter()
                }
            }

            Section {
                Toggle("Cycle sizes when repeating an action", isOn: $cyclesSizes)
            } footer: {
                Text("Pressing the Left, Right, Top or Bottom shortcut again switches the window between half, a third and two thirds of the screen.")
                    .formFooter()
            }

            Section {
                HStack {
                    Link(destination: URL(string: "https://github.com/videlov/ShiftIt")!) {
                        Label("ShiftIt on GitHub", systemImage: "arrow.up.forward.square")
                    }
                    Spacer()
                    Button("Quit ShiftIt") {
                        NSApp.terminate(nil)
                    }
                    .buttonStyle(.glass)
                }
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Shortcuts

private struct ShortcutsPage: View {
    @EnvironmentObject private var model: SettingsModel
    @State private var confirmsRestore = false

    var body: some View {
        Form {
            ForEach(ShiftItActions.groups) { group in
                Section(group.title) {
                    ForEach(group.actions) { action in
                        LabeledContent {
                            ShortcutField(action: action)
                        } label: {
                            Label {
                                Text(action.label)
                            } icon: {
                                ActionIcon(symbol: action.symbol)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            Section {
                HStack(alignment: .center, spacing: 12) {
                    Text("Click a shortcut and type the new one. Delete removes it, Esc keeps it.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                    Button("Restore Defaults…") {
                        confirmsRestore = true
                    }
                    .buttonStyle(.glass)
                }
            }
        }
        .formStyle(.grouped)
        .confirmationDialog("Restore the default shortcuts?", isPresented: $confirmsRestore) {
            Button("Restore Defaults", role: .destructive) {
                model.restoreDefaultShortcuts()
            }
        } message: {
            Text("Every action gets back the shortcut it had when ShiftIt was installed.")
        }
    }
}

/// A shortcut in a glass capsule: click it to record a new one.
private struct ShortcutField: View {
    @EnvironmentObject private var model: SettingsModel
    let action: ShiftItActionInfo

    private var shortcut: Shortcut { model.shortcut(for: action) }
    private var isRecording: Bool { model.recordingAction == action.id }
    private var isRejected: Bool { model.rejectedAction == action.id }

    var body: some View {
        HStack(spacing: 8) {
            if !isRecording, let other = model.conflicts(for: action).first {
                Image(systemName: "exclamationmark.triangle.fill")
                    .symbolRenderingMode(.multicolor)
                    .help(String(format: NSLocalizedString("%@ has the same shortcut", comment: ""), other.label))
            }

            HStack(spacing: 6) {
                Button {
                    model.toggleRecording(action.id)
                } label: {
                    Text(title)
                        .font(isShowingShortcut ? .system(.body, design: .rounded).weight(.medium) : .callout)
                        .foregroundStyle(titleStyle)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(action.label))
                .accessibilityValue(Text(shortcut.isEmpty ? "" : shortcut.displayString))

                if isRecording {
                    Image(systemName: "record.circle")
                        .foregroundStyle(.red)
                        .symbolEffect(.pulse)
                } else if !shortcut.isEmpty {
                    Button {
                        model.set(.none, for: action.id)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                    .help("Remove shortcut")
                }
            }
            .frame(width: 128)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .glassEffect(glass, in: .capsule)
        }
        .animation(.snappy(duration: 0.2), value: isRecording)
    }

    private var isShowingShortcut: Bool {
        !isRecording && !isRejected && !shortcut.isEmpty
    }

    private var title: String {
        if isRejected {
            return NSLocalizedString("Add ⌘, ⌥ or ⌃", comment: "A shortcut needs one of these modifiers")
        }
        if isRecording {
            return model.recordingFlags.isEmpty
                ? NSLocalizedString("Type shortcut", comment: "")
                : SIKeyboard.symbols(for: model.recordingFlags)
        }
        return shortcut.isEmpty ? NSLocalizedString("Record shortcut", comment: "") : shortcut.displayString
    }

    private var titleStyle: AnyShapeStyle {
        if isRejected { return AnyShapeStyle(.orange) }
        if isRecording { return AnyShapeStyle(.tint) }
        return shortcut.isEmpty ? AnyShapeStyle(.secondary) : AnyShapeStyle(.primary)
    }

    private var glass: Glass {
        isRecording ? .regular.tint(.accentColor.opacity(0.35)).interactive() : .regular.interactive()
    }
}

// MARK: - Resize

private struct ResizePage: View {
    // SizeDeltaType in ShiftItApp.h
    private static let fixedSize = 3001, windowPercent = 3002, screenPercent = 3003

    @AppStorage("sizeDeltaType") private var deltaType = screenPercent
    @AppStorage("fixedSizeWidthDelta") private var fixedWidth = 50
    @AppStorage("fixedSizeHeightDelta") private var fixedHeight = 28
    @AppStorage("windowSizeDelta") private var windowDelta = 10.0
    @AppStorage("screenSizeDelta") private var screenDelta = 6.25

    var body: some View {
        Form {
            Section {
                Picker("Step", selection: $deltaType) {
                    Text("Fixed size").tag(Self.fixedSize)
                    Text("Percent of the window").tag(Self.windowPercent)
                    Text("Percent of the screen").tag(Self.screenPercent)
                }

                switch deltaType {
                case Self.fixedSize:
                    NumberSetting(title: "Width", value: $fixedWidth, range: 1...999, unit: "px")
                    NumberSetting(title: "Height", value: $fixedHeight, range: 1...999, unit: "px")
                case Self.windowPercent:
                    PercentSetting(title: "Size", value: $windowDelta, range: 0.25...100)
                default:
                    PercentSetting(title: "Size", value: $screenDelta, range: 0.25...100)
                }
            } header: {
                Text("Make Larger and Make Smaller")
            } footer: {
                Text("How much Make Larger and Make Smaller change the size of the window each time.")
                    .formFooter()
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Anchors

private struct AnchorsPage: View {
    @AppStorage("marginsEnabled") private var anchorsEnabled = false
    @AppStorage("topMargin") private var top = 0
    @AppStorage("leftMargin") private var left = 0
    @AppStorage("bottomMargin") private var bottom = 0
    @AppStorage("rightMargin") private var right = 0

    var body: some View {
        Form {
            Section {
                Toggle("Anchor windows to the screen edges", isOn: $anchorsEnabled)
            } footer: {
                Text("A window that ends within these margins of a screen edge is moved onto the edge with the next action. This helps apps such as Terminal, which resize in steps rather than to the exact size.")
                    .formFooter()
            }

            Section("Margins") {
                MarginsDiagram(top: top, left: left, bottom: bottom, right: right, enabled: anchorsEnabled)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                NumberSetting(title: "Top", value: $top, range: 0...100, unit: "px")
                NumberSetting(title: "Left", value: $left, range: 0...100, unit: "px")
                NumberSetting(title: "Bottom", value: $bottom, range: 0...100, unit: "px")
                NumberSetting(title: "Right", value: $right, range: 0...100, unit: "px")
            }
            .disabled(!anchorsEnabled)
        }
        .formStyle(.grouped)
    }
}

/// A screen with its margins drawn to scale up to 100 px, and a window anchored to the top left.
private struct MarginsDiagram: View {
    let top: Int, left: Int, bottom: Int, right: Int
    let enabled: Bool

    var body: some View {
        let scale = 0.32  // points per pixel; a 100 px margin is 32 pt wide
        let width = 248.0, height = 150.0
        let inner = CGRect(x: Double(left) * scale, y: Double(top) * scale,
                           width: width - Double(left + right) * scale,
                           height: height - Double(top + bottom) * scale)
        let accent = enabled ? Color.accentColor : Color.secondary

        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LinearGradient(colors: [accent.opacity(0.28), accent.opacity(0.12)],
                                     startPoint: .top, endPoint: .bottom))

            // the margins
            Path { path in
                path.addRect(CGRect(x: 0, y: 0, width: width, height: height))
                path.addRect(inner)
            }
            .fill(accent.opacity(0.35), style: FillStyle(eoFill: true))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            Rectangle()
                .strokeBorder(accent.opacity(0.9), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .frame(width: max(inner.width, 0), height: max(inner.height, 0))
                .offset(x: inner.minX, y: inner.minY)

            // a window anchored to the top left corner
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(.background)
                .overlay(alignment: .topLeading) {
                    HStack(spacing: 3) {
                        Circle().fill(.red.opacity(0.8))
                        Circle().fill(.yellow.opacity(0.8))
                        Circle().fill(.green.opacity(0.8))
                    }
                    .frame(width: 26, height: 6)
                    .padding(5)
                }
                .shadow(color: .black.opacity(0.2), radius: 3, y: 1)
                .frame(width: 96, height: 62)

            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(.separator, lineWidth: 1)
        }
        .frame(width: width, height: height)
        .accessibilityHidden(true)
    }
}

// MARK: - Advanced

private struct AdvancedPage: View {
    @State private var debugLogging = SISettingsSupport.debugLogging
    @State private var logFile = SISettingsSupport.debugLogFile

    var body: some View {
        Form {
            Section {
                Toggle("Write a debug log", isOn: $debugLogging)
                    .onChange(of: debugLogging) { _, newValue in
                        SISettingsSupport.debugLogging = newValue
                        debugLogging = SISettingsSupport.debugLogging
                        logFile = SISettingsSupport.debugLogFile
                    }

                LabeledContent("Log file") {
                    HStack(spacing: 10) {
                        if debugLogging, let logFile {
                            Text(verbatim: (logFile as NSString).lastPathComponent)
                                .font(.callout.monospaced())
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .help(logFile)
                        } else {
                            Text("None")
                                .foregroundStyle(.secondary)
                        }
                        Button("Show in Finder") {
                            if let logFile {
                                NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: logFile)])
                            }
                        }
                        .buttonStyle(.glass)
                        .disabled(!debugLogging || logFile == nil)
                    }
                }
            } footer: {
                Text("If ShiftIt misbehaves, turn this on, repeat what went wrong and attach the log file to your report.")
                    .formFooter()
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Shared controls

/// A whole number with a text field, a unit and a stepper.
private struct NumberSetting: View {
    let title: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>
    let unit: String

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 6) {
                TextField(title, value: $value, format: .number.grouping(.never))
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .frame(width: 56)
                Text(verbatim: unit)
                    .foregroundStyle(.secondary)
                    .frame(width: 18, alignment: .leading)
                Stepper(title, value: $value, in: range)
                    .labelsHidden()
            }
        }
        .onChange(of: value) { _, newValue in
            value = min(max(newValue, range.lowerBound), range.upperBound)
        }
    }
}

/// A percentage in steps of 0.25.
private struct PercentSetting: View {
    let title: LocalizedStringKey
    @Binding var value: Double
    let range: ClosedRange<Double>

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 6) {
                TextField(title, value: $value, format: .number.precision(.fractionLength(0...2)))
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .frame(width: 56)
                Text(verbatim: "%")
                    .foregroundStyle(.secondary)
                    .frame(width: 18, alignment: .leading)
                Stepper(title, value: $value, in: range, step: 0.25)
                    .labelsHidden()
            }
        }
        .onChange(of: value) { _, newValue in
            value = min(max(newValue, range.lowerBound), range.upperBound)
        }
    }
}

private extension Text {
    /// The look of an explanation under a section.
    func formFooter() -> some View {
        font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// An action's icon: its SF Symbol, or the one SIMenuSymbols draws where SF Symbols has none.
struct ActionIcon: View {
    let symbol: String

    var body: some View {
        if let image = SIMenuSymbols.drawnImage(symbol) {
            Image(nsImage: image)
                .renderingMode(.template)
        } else {
            Image(systemName: symbol)
        }
    }
}
