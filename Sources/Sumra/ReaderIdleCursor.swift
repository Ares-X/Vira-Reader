#if os(macOS)
import SwiftUI

/// AppKit owns cursor visibility. Attach only to a fullscreen reader with the
/// preference enabled and ask the window which view actually owns the pointer.
@MainActor
struct ReaderIdleCursor: NSViewRepresentable {
    let state: ReaderState
    let topClearance: CGFloat
    let bottomClearance: CGFloat

    func makeNSView(context: Context) -> Host {
        let view = Host()
        view.state = state
        return view
    }
    func updateNSView(_ view: Host, context: Context) {
        view.state = state
        view.topClearance = topClearance
        view.bottomClearance = bottomClearance
        view.eligibilityChanged()
    }
    static func dismantleNSView(_ view: Host, coordinator: ()) { view.detach() }

    final class Host: NSView {
        weak var state: ReaderState?
        var topClearance: CGFloat = 0
        var bottomClearance: CGFloat = 0
        private var monitor: Any?
        private var idle: Task<Void, Never>?
        private var hiddenForIdle = false
        private var menuTracking = false

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewWillMove(toWindow newWindow: NSWindow?) {
            detach()
            super.viewWillMove(toWindow: newWindow)
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window else { return }
            let events: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDown, .rightMouseDown, .otherMouseDown,
                .leftMouseUp, .rightMouseUp, .otherMouseUp, .scrollWheel, .magnify]
            monitor = NSEvent.addLocalMonitorForEvents(matching: events) { [weak self] event in
                self?.pointerActivity()
                return event
            }
            let notifications = NotificationCenter.default
            for name in [NSWindow.didBecomeKeyNotification, NSWindow.didResignKeyNotification,
                         NSWindow.willExitFullScreenNotification, NSWindow.willCloseNotification] {
                notifications.addObserver(self, selector: #selector(windowChanged), name: name, object: window)
            }
            for name in [NSMenu.didBeginTrackingNotification, NSMenu.didEndTrackingNotification] {
                notifications.addObserver(self, selector: #selector(menuChanged), name: name, object: nil)
            }
            notifications.addObserver(self, selector: #selector(applicationResigned(_:)),
                name: NSApplication.didResignActiveNotification, object: NSApp)
            schedule()
        }

        @objc private func windowChanged(_ notification: Notification) {
            if notification.name == NSWindow.didBecomeKeyNotification { schedule() }
            else { stop() }
        }

        @objc private func menuChanged(_ notification: Notification) {
            menuTracking = notification.name == NSMenu.didBeginTrackingNotification
            if menuTracking { stop() }
            else { schedule() }
        }

        @objc private func applicationResigned(_ notification: Notification) { stop() }

        private var active: Bool {
            guard NSApp.isActive, let window, window.isKeyWindow, window.styleMask.contains(.fullScreen),
                  window.attachedSheet == nil, !menuTracking, let state else { return false }
            return state.hasDocument && state.presentationBlank == nil && state.nativePDFAnnotationTool == nil
                && state.nativePDFFormEditor == nil
        }

        private func pointerActivity() {
            stop()
            schedule()
        }

        func eligibilityChanged() {
            if hiddenForIdle && (!active || !pointerOverPage()) { stop() }
        }

        private func schedule() {
            guard idle == nil, active, NSEvent.pressedMouseButtons == 0 else { return }
            idle = Task { [weak self] in
                do { try await Task.sleep(for: .seconds(2)) }
                catch { return }
                guard !Task.isCancelled, let self else { return }
                idle = nil
                guard active && NSEvent.pressedMouseButtons == 0 && pointerOverPage() else { return }
                NSCursor.setHiddenUntilMouseMoves(true)
                hiddenForIdle = true
            }
        }

        private func pointerOverPage() -> Bool {
            guard let window, let state, let content = window.contentView else { return false }
            let screenPoint = NSEvent.mouseLocation
            let point = window.convertPoint(fromScreen: screenPoint)
            let local = convert(point, from: nil)
            // The floating controls overlay the document. The progress bar
            // keeps its full hover area even when its pixels are faded out.
            guard bounds.contains(local), local.y >= bounds.minY + bottomClearance,
                  local.y < bounds.maxY - topClearance,
                  NSWindow.windowNumber(at: screenPoint, belowWindowWithWindowNumber: 0) == window.windowNumber,
                  let hit = content.hitTest(content.superview?.convert(point, from: nil) ?? point) else { return false }
            return Self.isPageHit(hit, at: point, state: state)
        }

        static func isPageHit(_ hit: NSView, at point: NSPoint, state: ReaderState) -> Bool {
            if let canvas = hit as? RasterCanvas.Canvas, canvas.state === state {
                let local = canvas.convert(point, from: nil)
                return canvas.renderingReady && canvas.visibleRect.contains(local)
                    && canvas.pageBounds.contains(local.applying(canvas.pageTransform.inverted()))
            }
            if TextReader.isReadingView(hit, for: state) {
                return hit.visibleRect.contains(hit.convert(point, from: nil))
            }
            guard let browser = state.browserView, hit === browser || hit.isDescendant(of: browser),
                  !(hit is NSControl) else { return false }
            return browser.visibleRect.contains(browser.convert(point, from: nil))
        }

        private func stop() {
            idle?.cancel(); idle = nil
            if hiddenForIdle {
                hiddenForIdle = false
                NSCursor.setHiddenUntilMouseMoves(false)
            }
        }

        func detach() {
            stop()
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
            menuTracking = false
            NotificationCenter.default.removeObserver(self)
        }
    }
}
#endif
