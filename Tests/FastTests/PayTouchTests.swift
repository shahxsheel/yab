import AppKit
import Combine
import LocalAuthenticationEmbeddedUI
import Testing
@testable import Fast

/// Touch ID's glyph in the pay sheet (PayTouch).
@MainActor
struct PayTouchTests {
    /// SwiftUI can draw the button while the change is being announced. The
    /// glyph has to be there by then, or the sheet shows the stand-in symbol
    /// and the finger goes unheard until the sheet is made again (#1454).
    @Test func theGlyphIsThereWhenItsChangeIsAnnounced() {
        let touch = PayTouch()
        var seen: [LAAuthenticationView?] = []
        let watch = touch.objectWillChange.sink { seen.append(touch.glyph) }
        defer { watch.cancel(); touch.stop() }

        touch.listen(reason: "test the pay sheet") { _ in }

        #expect(touch.glyph != nil)
        #expect(seen.count == 1)
        #expect(seen.last.flatMap { $0 } === touch.glyph)
    }

    /// macOS cancels a question whose glyph has no size, and pauses one
    /// whose glyph is in no window: it waits until the glyph has both.
    @Test func theFingerIsAskedForOnlyOnceTheGlyphIsDrawn() throws {
        let touch = PayTouch()
        defer { touch.stop() }
        touch.listen(reason: "test the pay sheet") { _ in }
        let glyph = try #require(touch.glyph)
        glyph.translatesAutoresizingMaskIntoConstraints = true

        glyph.frame = NSRect(x: 0, y: 0, width: 16, height: 16)
        touch.shown(glyph)
        #expect(touch.waiting, "in no window")

        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 40, height: 40), styleMask: [.borderless], backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        window.contentView?.addSubview(glyph)
        glyph.frame = .zero
        touch.shown(glyph)
        #expect(touch.waiting, "no size yet")

        glyph.frame = NSRect(x: 0, y: 0, width: 16, height: 16)
        touch.shown(glyph)
        #expect(!touch.waiting)
    }
}
