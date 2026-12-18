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

/// The Settings window: a toolbar with one tab per page, each page a SwiftUI form.
@objc(SISettingsWindowController)
final class SettingsWindowController: NSWindowController, NSWindowDelegate {
    private let model: SettingsModel

    @objc init() {
        model = SettingsModel()
        let tabs = SettingsTabViewController(model: model)
        let window = NSWindow(contentViewController: tabs)
        window.styleMask = [.titled, .closable]
        window.toolbarStyle = .preference
        window.isReleasedWhenClosed = false
        super.init(window: window)
        window.delegate = self
        // ShiftIt has no Dock icon, so a Settings window behind other apps' windows is hard to find:
        // it closes when another app becomes active, as Flycut's does.
        NotificationCenter.default.addObserver(
            self, selector: #selector(applicationDidResignActive(_:)),
            name: NSApplication.didResignActiveNotification, object: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    @objc func showSettings() {
        model.reload()
        guard let window else { return }
        if !window.isVisible {
            window.center()
        }
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    @objc private func applicationDidResignActive(_ notification: Notification) {
        window?.close()
    }

    func windowDidResignKey(_ notification: Notification) {
        model.stopRecording()
    }

    func windowWillClose(_ notification: Notification) {
        model.stopRecording()
    }
}

/// Toolbar tabs that resize the window to the size of each page.
private final class SettingsTabViewController: NSTabViewController {
    init(model: SettingsModel) {
        super.init(nibName: nil, bundle: nil)
        tabStyle = .toolbar
        transitionOptions = [.crossfade, .allowUserInteraction]
        canPropagateSelectedChildViewControllerTitle = true

        for page in SettingsPage.allCases {
            let content = page.content
                .frame(width: SettingsPage.width, height: page.height)
                .environmentObject(model)
            let host = NSHostingController(rootView: AnyView(content))
            host.sizingOptions = [.preferredContentSize]
            host.title = page.title

            let item = NSTabViewItem(viewController: host)
            item.identifier = page.rawValue
            item.label = page.title
            item.image = NSImage(systemSymbolName: page.symbol, accessibilityDescription: page.title)
            addTabViewItem(item)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) {
        super.tabView(tabView, didSelect: tabViewItem)
        guard let window = view.window, let size = tabViewItem?.viewController?.preferredContentSize,
              size != .zero
        else { return }

        // keep the top left corner in place, as macOS settings windows do
        let contentRect = window.contentRect(forFrameRect: window.frame)
        var frame = window.frameRect(forContentRect: NSRect(origin: contentRect.origin, size: size))
        frame.origin.y = window.frame.maxY - frame.height
        window.setFrame(frame, display: true, animate: window.isVisible)
    }
}
