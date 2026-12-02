#if os(macOS)
import AppKit
import ApplicationServices
import SwiftUI
import SumraCore
import XCTest
@testable import Sumra

@MainActor
final class CommandPaletteAccessibilityTests: XCTestCase {
    func testUnavailableCommandRowsExposeDisabledNativeAccessibility() async throws {
        _ = NSApplication.shared
        NSApp.finishLaunching()
        let defaults = UserDefaults.standard, savedLanguage = defaults.object(forKey: "language")
        defaults.set("en", forKey: "language")
        defer { defaults.set(savedLanguage, forKey: "language") }
        for withDocument in [false, true] {
            let state = ReaderState(recordsHistory: false)
            if withDocument {
                state.document = ReadingDocument(url: URL(fileURLWithPath: "/palette-accessibility.txt"), content: .text("Reader text"))
            }
            // Search includes actions with different availability on Home and text.
            state.paletteMode = "> Save"
            let host = NSHostingView(rootView: CommandPalette(state: state, open: {}, perform: { $0() }))
            let window = NSWindow(contentRect: NSRect(x: -3000, y: -3000, width: 720, height: 460),
                                  styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.title = "Palette accessibility \(withDocument)"
            window.contentView = host
            window.orderBack(nil)
            defer { window.orderOut(nil); window.contentView = nil; window.close(); state.windowClosed() }
            let commands = [ReaderMenuCommand.save, .saveTabGroup, .saveImage]
            let rows = try await waitForRows(commands.map(\.id), window: window, host: host)
            for (command, row) in zip(commands, rows) {
                XCTAssertEqual(attribute(row, kAXRoleAttribute) as? String, kAXButtonRole)
                XCTAssertEqual((attribute(row, kAXEnabledAttribute) as? NSNumber)?.boolValue, command.enabled(state),
                               "\(command.id) must advertise actual availability, document=\(withDocument)")
            }
        }
    }

    func testPaletteDisplaysAndSearchesCurrentShortcuts() async throws {
        _ = NSApplication.shared
        NSApp.finishLaunching()
        let defaults = UserDefaults.standard, keys = ["language", "shortcuts", "externalCommands", "customCommands"]
        let previous = keys.map { defaults.object(forKey: $0) }
        defer { for (key, value) in zip(keys, previous) { defaults.set(value, forKey: key) } }
        defaults.set("en", forKey: "language")
        defaults.set("""
        [{"name":"External Probe","arguments":["open","{file}"],"shortcut":"cmd+f"}]
        """, forKey: "externalCommands")
        defaults.set("[]", forKey: "customCommands")
        let findID = ReaderMenuCommand.find.id
        let probeID = "external:External Probe"

        func check(_ mode: String, rows ids: [String], verify: ([AXUIElement], AXUIElement) throws -> Void) async throws {
            let state = ReaderState(recordsHistory: false)
            state.document = ReadingDocument(url: URL(fileURLWithPath: "/palette-shortcuts.txt"), content: .text("Reader text"))
            state.paletteMode = mode
            let host = NSHostingView(rootView: CommandPalette(state: state, open: {}, perform: { $0() }))
            let window = NSWindow(contentRect: NSRect(x: -3000, y: -3000, width: 720, height: 460),
                                  styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.title = "Palette shortcuts \(mode)"
            window.contentView = host
            window.orderBack(nil)
            defer { window.orderOut(nil); window.contentView = nil; window.close(); state.windowClosed() }
            let rows = try await waitForRows(ids, window: window, host: host)
            let owner = try XCTUnwrap(accessibilityWindow(window))
            try verify(rows, owner)
        }
        func rowText(_ row: AXUIElement) -> String {
            [kAXTitleAttribute, kAXDescriptionAttribute, kAXValueAttribute]
                .compactMap { attribute(row, $0) as? String }.joined(separator: " ")
        }

        defaults.set(#"{"find":"ctrl+alt+u;ctrl+alt+i"}"#, forKey: "shortcuts")
        try await check("> ctrl+alt+i", rows: [findID]) { rows, _ in
            XCTAssertTrue(rowText(rows[0]).contains("ctrl+alt+u;ctrl+alt+i"))
        }
        try await check("> cmd+f", rows: [probeID]) { rows, owner in
            XCTAssertTrue(rowText(rows[0]).contains("cmd+f"))
            XCTAssertNil(find("palette-row:" + findID, in: owner))
        }

        defaults.set(#"{"find":""}"#, forKey: "shortcuts")
        try await check("> Find", rows: [findID]) { rows, _ in
            XCTAssertTrue(rowText(rows[0]).contains("Find"))
            XCTAssertFalse(rowText(rows[0]).contains("cmd+f"))
        }
        try await check("> cmd+f", rows: [probeID]) { _, owner in
            XCTAssertNil(find("palette-row:" + findID, in: owner))
        }

        defaults.set("{}", forKey: "shortcuts")
        try await check("> cmd+f", rows: [findID, probeID]) { rows, _ in
            XCTAssertTrue(rowText(rows[0]).contains("cmd+f"))
        }
    }

    private func waitForRows<Content: View>(_ ids: [String], window: NSWindow,
                                          host: NSHostingView<Content>) async throws -> [AXUIElement] {
        // Inspect only this process; no global accessibility-trust request or user input.
        let deadline = Date(timeIntervalSinceNow: 2)
        while Date() < deadline {
            host.layoutSubtreeIfNeeded()
            if let target = accessibilityWindow(window) {
                let rows = ids.compactMap { find("palette-row:" + $0, in: target) }
                if rows.count == ids.count { return rows }
            }
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTFail("The owned palette must publish its command rows")
        throw NSError(domain: "CommandPaletteAccessibilityTests", code: 1)
    }

    private func accessibilityWindow(_ window: NSWindow) -> AXUIElement? {
        let application = AXUIElementCreateApplication(getpid())
        let windows = attribute(application, kAXWindowsAttribute) as? [AXUIElement] ?? []
        return windows.first { attribute($0, kAXTitleAttribute) as? String == window.title }
    }

    private func attribute(_ element: AXUIElement, _ key: String) -> CFTypeRef? {
        var value: CFTypeRef?
        AXUIElementCopyAttributeValue(element, key as CFString, &value)
        return value
    }

    private func find(_ identifier: String, in element: AXUIElement) -> AXUIElement? {
        if attribute(element, kAXIdentifierAttribute) as? String == identifier { return element }
        for child in attribute(element, kAXChildrenAttribute) as? [AXUIElement] ?? [] {
            if let found = find(identifier, in: child) { return found }
        }
        return nil
    }
}
#endif
