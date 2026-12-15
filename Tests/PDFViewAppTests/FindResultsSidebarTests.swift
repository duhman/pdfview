import AppKit
@preconcurrency import Quartz
import SwiftUI
import Testing
@testable import PDFViewApp

/// Reading a result's excerpt requires checking the document's copy permission first.
private final class PreviewTrackingDocument: PDFDocument {
    private(set) var permissionChecks = 0

    override var allowsCopying: Bool {
        permissionChecks += 1
        return super.allowsCopying
    }
}

@MainActor
struct FindResultsSidebarTests {
    @Test func onlyVisibleRowsReadTextAndClosingFromTheLastMatchIsSafe() async throws {
        let count = 180
        let fixture = try ExportFixture.document(mediaBoxes: Array(
            repeating: CGRect(x: 0, y: 0, width: 400, height: 600), count: count
        ))
        let data = try #require(fixture.dataRepresentation())
        let document = try #require(PreviewTrackingDocument(data: data))
        let pdfView = PDFView(frame: CGRect(x: 0, y: 0, width: 500, height: 400))
        pdfView.document = document
        let reader = ReaderController()
        reader.attach(to: pdfView, fileURL: nil)
        defer { reader.detach() }
        reader.find.show()
        reader.find.search("Original")
        try await finish(reader.find)
        try #require(reader.find.state.count == count)
        let before = document.permissionChecks
        reader.find.showsResults = true
        let window = makeWindow(for: reader)
        defer { window.close() }
        try await render(window)
        let initialChecks = document.permissionChecks - before
        #expect(initialChecks > 0)
        #expect(initialChecks < count / 2)
        reader.find.advance(backwards: true)
        try await render(window)
        #expect(reader.find.state.currentIndex == count - 1)
        #expect(document.permissionChecks > before + initialChecks)
        reader.find.close()
        try await render(window)
        #expect(!reader.showsSidebar)
    }

    private func finish(_ find: FindController) async throws {
        let start = ContinuousClock.now
        while find.state.isSearching, start.duration(to: .now) < .seconds(10) {
            try await Task.sleep(for: .milliseconds(5))
        }
        try #require(!find.state.isSearching)
    }

    private func makeWindow(for reader: ReaderController) -> NSWindow {
        let controller = NSHostingController(rootView: ReaderSidebar(reader: reader))
        let frame = CGRect(x: 0, y: 0, width: 240, height: 360)
        let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentViewController = controller
        window.setContentSize(frame.size)
        return window
    }

    private func render(_ window: NSWindow) async throws {
        for _ in 0 ..< 4 {
            window.contentView?.layoutSubtreeIfNeeded()
            window.displayIfNeeded()
            try await Task.sleep(for: .milliseconds(10))
        }
    }
}
