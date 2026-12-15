import AppKit
@preconcurrency import Quartz
import Testing
@testable import PDFViewApp

/// Count the selections handed to PDFKit, independent of CPU speed and test runner load.
private final class HighlightTrackingView: PDFView {
    private(set) var updates = 0
    private(set) var selectionsPublished = 0

    override var highlightedSelections: [PDFSelection]? {
        didSet {
            if let count = highlightedSelections?.count, count > 0 {
                updates += 1
                selectionsPublished += count
            }
        }
    }
}

@MainActor
struct FindPerformanceTests {
    @Test func denseSearchPublishesLinearWorkAndKeepsEveryMatch() async throws {
        let count = 173
        let document = try ExportFixture.document(mediaBoxes: Array(
            repeating: CGRect(x: 0, y: 0, width: 400, height: 600), count: count
        ))
        let view = HighlightTrackingView(frame: CGRect(x: 0, y: 0, width: 500, height: 450))
        view.document = document
        let find = FindController()
        find.attach(to: view)
        defer { find.close() }
        find.show()
        let start = ContinuousClock.now
        find.search("Original")
        while find.state.isSearching, start.duration(to: .now) < .seconds(15) {
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(!find.state.isSearching)
        #expect(find.state.count == count)
        #expect(view.highlightedSelections?.count == count)
        #expect(view.selectionsPublished <= 3 * count)
        #expect(view.updates <= 10)
        find.advance(backwards: true)
        #expect(view.currentSelection?.pages.first === document.page(at: count - 1))
    }

    @Test func aQueryWithoutAReadableDocumentDoesNotSearchForever() {
        let view = PDFView()
        let find = FindController()
        find.attach(to: view)
        defer { find.close() }
        find.search("missing")
        #expect(!find.state.isSearching)
        #expect(find.state.isEmpty)
    }
}
