#if os(macOS)
import AppKit
import SwiftUI
import XCTest
@testable import Sumra

@MainActor
final class BookmarkWindowTests: XCTestCase {
    func testNativeBookmarkRowRoutesActivationAndContextActions() throws {
        _ = NSApplication.shared
        let defaults = UserDefaults.standard
        let original = defaults.object(forKey: "bookmarks")
        let bookmark = ReaderBookmark(title: "Example bookmark", path: "/example.txt",
                                      position: .init(page: 0))
        defaults.set(try JSONEncoder().encode([bookmark]), forKey: "bookmarks")
        defer { defaults.set(original, forKey: "bookmarks") }
        var opened: UUID?
        let host = NSHostingView(rootView: BookmarkBrowser { opened = $0.id })
        let window = NSWindow(contentRect: CGRect(x: 2200, y: 100, width: 440, height: 300),
                              styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        defer {
            window.contentView = nil
            window.close()
        }
        host.layoutSubtreeIfNeeded()

        func bookmarkButton(_ view: NSView) -> NSButton? {
            if let button = view as? NSButton, button.accessibilityLabel() == bookmark.title { return button }
            return view.subviews.lazy.compactMap(bookmarkButton).first
        }

        let button = try XCTUnwrap(bookmarkButton(host))
        XCTAssertTrue(button.isAccessibilityElement())
        XCTAssertTrue(button.acceptsFirstResponder)
        let rowCenter = button.convert(NSPoint(x: button.bounds.midX, y: button.bounds.midY), to: host.superview)
        XCTAssertTrue(host.hitTest(rowCenter) === button)
        XCTAssertTrue(button.accessibilityPerformPress())
        XCTAssertEqual(opened, bookmark.id)

        let menu = try XCTUnwrap(button.menu)
        menu.update()
        XCTAssertEqual(menu.items.map(\.title), [L("Rename"), L("Delete"), L("Sort by Name")])
        let delete = try XCTUnwrap(menu.item(withTitle: L("Delete")))
        XCTAssertTrue(NSApp.sendAction(try XCTUnwrap(delete.action), to: delete.target, from: delete))
        XCTAssertTrue(ReaderBookmark.saved.isEmpty)
    }
}
#endif
