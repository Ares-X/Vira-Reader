#if os(macOS)
import SwiftUI
import XCTest
@testable import Sumra

@MainActor
final class ReaderStatusNoticeTests: XCTestCase {
    func testNoticesExpireWithoutClearingPersistentStatus() async throws {
        let state = ReaderState(recordsHistory: false)
        let document = ReadingDocument(url: URL(fileURLWithPath: "/tmp/notice.txt"), content: .text("Page"))
        state.document = document
        state.status = "File changed on disk; unsaved edits remain open"
        state.showStatusNotice("Saved page image")
        state.showStatusNotice("Exported 2 page images")
        await Task.yield()
        XCTAssertEqual(state.visibleStatusNotice, "Exported 2 page images")
        try await waitForReaderFeedback { state.visibleStatusNotice == nil }
        XCTAssertEqual(state.status, "File changed on disk; unsaved edits remain open")

        state.showStatusNotice("Saved page image")
        state.document = ReadingDocument(url: document.url, content: .text("Replacement"))
        XCTAssertNil(state.visibleStatusNotice)
        state.windowClosed()
    }

    func testSavingAndClearingFormatDefaultsPreservesReaderStatus() throws {
        let defaults = UserDefaults.standard
        let original = defaults.object(forKey: "formatDefaults")
        defer { defaults.set(original, forKey: "formatDefaults") }
        defaults.set("{}", forKey: "formatDefaults")
        let state = ReaderState(recordsHistory: false)
        state.document = ReadingDocument(url: URL(fileURLWithPath: "/tmp/format-defaults.txt"), content: .text("Page"))
        defer { state.windowClosed() }
        state.status = "Searching…"

        state.saveFormatDefaults()
        XCTAssertNotEqual(defaults.string(forKey: "formatDefaults"), "{}")
        XCTAssertEqual(state.status, "Searching…")
        XCTAssertNil(state.visibleStatusNotice)

        state.saveFormatDefaults(clear: true)
        XCTAssertEqual(defaults.string(forKey: "formatDefaults"), "{}")
        XCTAssertEqual(state.status, "Searching…")
        XCTAssertNil(state.visibleStatusNotice)
        XCTAssertNil(state.error)
    }
}

@MainActor
final class ReaderThumbnailKeyboardTests: XCTestCase {
    func testArrowSelectionAndReturnOpenThumbnailWhileKeepingSidebarFocus() async throws {
        _ = NSApplication.shared
        let state = ReaderState(recordsHistory: false)
        state.document = try nativePDFReadingFixture(pageCount: 3)
        state.flow = "paged"
        state.spread = false
        state.showThumbnails = true
        let window = NSWindow(contentRect: CGRect(x: -3000, y: -3000, width: 800, height: 600),
            styleMask: .titled, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: ReaderView(state: state))
        window.orderBack(nil)
        defer { state.windowClosed(); window.contentView = nil; window.close() }

        func responder(in view: NSView) -> ReaderListKeys.KeyView? {
            if let keys = view as? ReaderListKeys.KeyView { return keys }
            return view.subviews.lazy.compactMap { responder(in: $0) }.first
        }
        try await waitForReaderFeedback {
            window.contentView?.layoutSubtreeIfNeeded()
            return state.count == 3 && window.contentView.flatMap(responder) != nil
        }
        let keys = try XCTUnwrap(window.contentView.flatMap(responder))
        XCTAssertTrue(window.makeFirstResponder(keys))

        func press(_ code: UInt16, _ character: String) throws {
            let event = try XCTUnwrap(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [],
                timestamp: 0, windowNumber: window.windowNumber, context: nil, characters: character,
                charactersIgnoringModifiers: character, isARepeat: false, keyCode: code))
            keys.keyDown(with: event)
        }
        try press(126, "\u{f700}")
        try press(125, "\u{f701}")
        try press(125, "\u{f701}")
        try press(126, "\u{f700}")
        XCTAssertEqual(state.page, 0)
        try press(36, "\r")
        try await waitForReaderFeedback { state.page == 1 }
        XCTAssertTrue(window.firstResponder === keys)
    }
}

@MainActor
final class ReaderIdleCursorTests: XCTestCase {
    func testOnlyTheRenderedPageCanHideThePointer() {
        _ = NSApplication.shared
        let state = ReaderState(recordsHistory: false)
        let window = NSWindow(contentRect: CGRect(x: -3000, y: -3000, width: 400, height: 400),
            styleMask: .titled, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer { window.close() }
        let canvas = RasterCanvas.Canvas(frame: CGRect(x: 100, y: 100, width: 200, height: 200))
        canvas.state = state
        canvas.visibleBounds = CGRect(x: 0, y: 0, width: 200, height: 200)
        canvas.pageBounds = CGRect(x: 10, y: 10, width: 180, height: 180)
        window.contentView?.addSubview(canvas)
        let center = canvas.convert(CGPoint(x: 100, y: 100), to: nil)
        let beyondPaper = canvas.convert(CGPoint(x: 2, y: 2), to: nil)
        XCTAssertFalse(ReaderIdleCursor.Host.isPageHit(canvas, at: center, state: state))
        canvas.renderingReady = true
        XCTAssertTrue(ReaderIdleCursor.Host.isPageHit(canvas, at: center, state: state))
        XCTAssertFalse(ReaderIdleCursor.Host.isPageHit(canvas, at: beyondPaper, state: state))
        XCTAssertFalse(ReaderIdleCursor.Host.isPageHit(NSButton(), at: center, state: state))
    }
}

@MainActor
private func waitForReaderFeedback(_ condition: () -> Bool) async throws {
    let clock = ContinuousClock()
    let deadline = clock.now.advanced(by: .seconds(6))
    while !condition() && clock.now < deadline { try await Task.sleep(for: .milliseconds(10)) }
    XCTAssertTrue(condition())
}
#endif
