import AppKit
import Observation
@preconcurrency import Quartz

@MainActor
@Observable
final class FindController {
    var isVisible = false
    var focusRequest = 0
    var showsResults = false
    var matchesCase = false {
        didSet {
            if oldValue != matchesCase, !state.query.isEmpty {
                search(state.query)
            }
        }
    }

    private(set) var state = FindState()
    private weak var view: PDFView?
    @ObservationIgnored private var matches: [PDFSelection] = []
    private weak var currentSelection: PDFSelection?
    private weak var searchDocument: PDFDocument?
    private var observers: [NSObjectProtocol] = []
    private var searchTask: Task<Void, Never>?

    var window: NSWindow? {
        view?.window
    }

    func attach(to view: PDFView) {
        self.view = view
    }

    func show() {
        isVisible = true
        focusRequest += 1
    }

    func search(_ query: String, asYouType: Bool = false) {
        stop()
        let generation = state.begin(query)
        clearHighlights()
        guard !query.isEmpty, let document = view?.document, !document.isLocked else {
            state.finish(generation: generation)
            return
        }
        searchTask = Task { [weak self, weak document] in
            if asYouType {
                try? await Task.sleep(for: .milliseconds(100))
            }
            await Task.yield()
            // PDFKit notifications have no query ID. Never overlap two searches on one document.
            while !Task.isCancelled, document?.isFinding == true {
                try? await Task.sleep(for: .milliseconds(10))
            }
            guard !Task.isCancelled, let self, state.generation == generation else { return }
            guard let document, view?.document === document, !document.isLocked else {
                state.finish(generation: generation)
                return
            }
            searchDocument = document
            observe(document, generation: generation)
            document.beginFindString(query, withOptions: matchesCase ? [] : .caseInsensitive)
        }
    }

    private func observe(_ document: PDFDocument, generation: Int) {
        let center = NotificationCenter.default
        let match = center.addObserver(
            forName: .PDFDocumentDidFindMatch,
            object: document,
            queue: .main
        ) { [weak self] notification in
            // Foundation guarantees this block runs on .main; its non-Sendable payload stays there.
            nonisolated(unsafe) let mainNotification = notification
            MainActor.assumeIsolated { self?.receive(mainNotification, generation: generation) }
        }
        let end = center.addObserver(
            forName: .PDFDocumentDidEndFind,
            object: document,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.finish(generation: generation) }
        }
        observers = [match, end]
    }

    private func receive(_ notification: Notification, generation: Int) {
        guard state.generation == generation, state.isSearching, view?.document === searchDocument,
              let selection = notification.userInfo?["PDFDocumentFoundSelection"] as? PDFSelection else { return }
        selection.color = .systemYellow.withAlphaComponent(0.5)
        matches.append(selection)
        // Publish the count and highlights together so the list and PDFKit both do linear
        // cumulative work. The first hit remains visible and navigable immediately.
        if matches.count.nonzeroBitCount == 1 {
            state.foundMatches(matches.count, generation: generation)
            view?.highlightedSelections = matches
        }
        if matches.count == 1 {
            selectCurrent()
        }
    }

    private func finish(generation: Int) {
        // A delayed end from a cancelled query must not finish the active one.
        guard state.generation == generation, searchDocument?.isFinding != true else { return }
        if view?.document === searchDocument, matches.count.nonzeroBitCount > 1 {
            state.foundMatches(matches.count, generation: generation)
            view?.highlightedSelections = matches
        }
        state.finish(generation: generation)
        removeObservers()
        searchDocument = nil
    }

    func advance(backwards: Bool = false) {
        if matches.count > state.count {
            state.foundMatches(matches.count, generation: state.generation)
        }
        state.advance(backwards: backwards)
        selectCurrent()
    }

    func select(_ index: Int) {
        guard matches.indices.contains(index), index < state.count else { return }
        state.select(index)
        selectCurrent()
    }

    func preview(at index: Int) -> FindResultPreview? {
        guard matches.indices.contains(index), let document = view?.document else { return nil }
        return FindResultPreview(selection: matches[index], document: document)
    }

    private func selectCurrent() {
        guard let view, let index = state.currentIndex, matches.indices.contains(index) else { return }
        let selection = matches[index]
        view.setCurrentSelection(selection, animate: !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
        currentSelection = view.currentSelection
        currentSelection?.color = .systemOrange.withAlphaComponent(0.7)
        view.go(to: selection)
    }

    func close() {
        stop()
        state.close()
        clearHighlights()
        showsResults = false
        isVisible = false
    }

    private func clearHighlights() {
        if !matches.isEmpty {
            matches = []
            view?.highlightedSelections = nil
        }
        if let currentSelection, view?.currentSelection === currentSelection {
            view?.clearSelection()
        }
        currentSelection = nil
    }

    private func stop() {
        searchTask?.cancel()
        searchTask = nil
        removeObservers()
        searchDocument?.cancelFindString()
        searchDocument = nil
    }

    private func removeObservers() {
        for observer in observers {
            NotificationCenter.default.removeObserver(observer)
        }
        observers = []
    }
}
