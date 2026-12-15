import AppKit
@preconcurrency import Quartz
import SwiftUI
import Testing
@testable import PDFViewApp

@MainActor
struct FindInteractionTests {
    @Test func firstKeystrokeAfterOpeningOrRepeatingFindBelongsToTheQuery() throws {
        let find = FindController()
        find.show()
        let host = NSHostingController(rootView: FindBar(find: find, onEscape: find.close))
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 800, height: 60),
            styleMask: [.titled],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentViewController = host
        defer {
            find.close()
            window.close()
        }

        // A key can already be queued when the field appears. Do not yield before sending it.
        host.view.layoutSubtreeIfNeeded()
        try window.sendEvent(keyEvent(0x61, keyCode: 0, function: false))
        #expect((window.firstResponder as? NSTextView)?.string == "a")
        find.show()
        host.view.layoutSubtreeIfNeeded()
        try window.sendEvent(keyEvent(0x62, keyCode: 11, function: false))
        #expect((window.firstResponder as? NSTextView)?.string == "b")
    }

    @Test func openingAndRepeatingFindFocusesAndSelectsTheQuery() async throws {
        let find = FindController()
        find.show()
        let field = DocumentSearchField(frame: CGRect(x: 0, y: 0, width: 240, height: 24))
        field.find = find
        field.stringValue = "Agreement"
        field.requestFocus(find.focusRequest)
        let window = NSWindow(contentRect: field.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = field
        defer { find.close() }
        await nextTurn()
        let editor = try #require(field.currentEditor())
        #expect(window.firstResponder === editor)
        #expect(editor.selectedRange == NSRange(location: 0, length: 9))
        editor.selectedRange = NSRange(location: 1, length: 0)
        field.requestFocus(find.focusRequest)
        await nextTurn()
        #expect(editor.selectedRange == NSRange(location: 1, length: 0))
        find.show()
        field.requestFocus(find.focusRequest)
        await nextTurn()
        #expect(editor.selectedRange == NSRange(location: 0, length: 9))
    }

    @Test func matchingCaseAndChoosingAResultRetainsPageContext() async throws {
        let view = PDFView(frame: CGRect(x: 0, y: 0, width: 500, height: 450))
        let document = try ExportFixture.document(mediaBoxes: Array(
            repeating: CGRect(x: 0, y: 0, width: 400, height: 600), count: 4
        ))
        view.document = document
        let find = FindController()
        find.attach(to: view)
        find.show()
        defer { find.close() }
        #expect(find.state.statusText.isEmpty)
        find.search("original", asYouType: true)
        #expect(find.state.statusText == "Searching…")
        find.search("PAGE", asYouType: true)
        try await finish(find)
        let preview = try #require(find.preview(at: 3))
        #expect(preview.page == "Page 4")
        #expect(preview.before + preview.match + preview.after == "Original page content")
        #expect(preview.match == "page")
        #expect(find.preview(at: 4) == nil)
        find.select(3)
        find.select(-1)
        #expect(view.currentSelection?.pages.first === document.page(at: 3))
        #expect(find.state.statusText == "4 of 4")
        find.matchesCase = true
        try await finish(find)
        #expect(find.state.statusText == "No matches")
        #expect(view.highlightedSelections?.isEmpty != false)
        #expect(view.currentSelection == nil)
        find.matchesCase = false
        try await finish(find)
        #expect(find.state.statusText == "1 of 4")
    }

    @Test func closingFindDoesNotClearAManualSelectionOrRestartDelayedWork() async throws {
        let document = try ExportFixture.document()
        let view = PDFView()
        view.document = document
        let manual = try #require(document.findString("content").first)
        let find = FindController()
        find.attach(to: view)
        find.show()
        find.search("page")
        try await finish(find)
        view.setCurrentSelection(manual, animate: false)
        find.search("Original", asYouType: true)
        find.close()
        try await Task.sleep(for: .milliseconds(150))
        #expect(view.currentSelection?.string == "content")
        #expect(view.highlightedSelections?.isEmpty != false)
        #expect(!find.state.isSearching)
        #expect(find.state.isEmpty)
    }

    @Test func replacingAnActiveQueryIgnoresALateEndFromThePreviousSearch() async throws {
        let document = try ExportFixture.document(mediaBoxes: Array(
            repeating: CGRect(x: 0, y: 0, width: 400, height: 600), count: 40
        ))
        let view = PDFView()
        view.document = document
        let find = FindController()
        find.attach(to: view)
        find.show()
        defer { find.close() }
        for query in ["Original", "content", "absent", "page"] {
            find.search(query)
            for _ in 0 ..< 100 where !document.isFinding {
                await Task.yield()
            }
            try #require(document.isFinding)
        }
        // The end notification has no query identifier. PDFKit still has a find in flight.
        NotificationCenter.default.post(name: .PDFDocumentDidEndFind, object: document)
        try await finish(find)
        #expect(find.state.count == 40)
        #expect(view.highlightedSelections?.allSatisfy { $0.string == "page" } == true)
    }

    @Test func resultExcerptsNeverJoinTwoUnrelatedLines() throws {
        let document = try ExportFixture.document(lines: [
            "The previous section ends here.", "Agreement terms", "New section starts here.",
        ])
        for query in ["Agreement", "terms", "gree"] {
            let selection = try #require(document.findString(query).first)
            let preview = try #require(FindResultPreview(selection: selection, document: document))
            #expect(preview.match == query)
            #expect(preview.before + preview.match + preview.after == "Agreement terms")
        }
    }

    @Test func restrictedDocumentShowsPageOnly() throws {
        let source = try ExportFixture.document()
        let options: [PDFDocumentWriteOption: Any] = [
            .ownerPasswordOption: "test-owner", .userPasswordOption: "test-reader", .accessPermissionsOption: 0,
        ]
        let bytes = try #require(source.dataRepresentation(options: options))
        let document = try #require(PDFDocument(data: bytes))
        try #require(document.unlock(withPassword: "test-reader"))
        try #require(!document.allowsCopying)
        let selection = try #require(document.findString("page").first)
        let preview = try #require(FindResultPreview(selection: selection, document: document))
        #expect(preview.page == "Page 1")
        #expect(preview.before.isEmpty && preview.match.isEmpty && preview.after.isEmpty)
        #expect(FindResultPreview(selection: selection, document: source) == nil)
    }

    @Test(arguments: [false, true])
    func closingResultsRestoresTheSidebar(wasOpen: Bool) {
        let reader = ReaderController()
        reader.sidebarVisible = wasOpen
        reader.find.show()
        reader.find.showsResults = true
        #expect(reader.showsSidebar)
        reader.find.close()
        #expect(reader.showsSidebar == wasOpen)
        reader.find.show()
        reader.find.showsResults = true
        reader.toggleSidebar()
        reader.find.close()
        #expect(!reader.showsSidebar)
    }

    private func nextTurn() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }

    private func finish(_ find: FindController) async throws {
        let start = ContinuousClock.now
        while find.state.isSearching, start.duration(to: .now) < .seconds(5) {
            try await Task.sleep(for: .milliseconds(5))
        }
        try #require(!find.state.isSearching)
    }
}
