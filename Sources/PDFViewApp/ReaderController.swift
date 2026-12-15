import AppKit
import Observation
@preconcurrency import Quartz

@MainActor
@Observable
final class ReaderController: NSObject {
    var sidebarVisible = false
    var showsSidebar: Bool {
        sidebarVisible || find.showsResults
    }

    func toggleSidebar() {
        let show = !showsSidebar
        find.showsResults = false
        sidebarVisible = show
    }

    var showGoToPage = false
    var displayMode: ReaderDisplayMode = .singleContinuous {
        didSet { view?.displayMode = displayMode.pdfKitMode }
    }

    var displaysAsBook = false {
        didSet { view?.displaysAsBook = displaysAsBook }
    }

    private(set) var pageIndex: Int?
    private(set) var pageCount = 0
    private(set) var pageLabel: String?
    private(set) var zoomPercent = 100
    private(set) var canGoBack = false
    private(set) var canGoForward = false
    private(set) var outline: [ReaderOutlineNode] = []
    private(set) var currentOutlineID: ObjectIdentifier?
    private(set) var printDisabledReason: String?
    private(set) weak var view: PDFView?
    let find = FindController()

    private(set) weak var observedClipView: NSClipView?
    private weak var indexedRoot: PDFOutline?
    private var outlineDestinations: [(pageIndex: Int, id: ObjectIdentifier)] = []
    private var pageRefreshPending = false
    private weak var attachedDocument: PDFDocument?
    private var fileURL: URL?
    private var restored = false
    private var isRestoring = false
    private var persistenceTask: Task<Void, Never>?
    private let defaults: UserDefaults
    private static let prefs = "reader.positions.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        super.init()
    }

    var pageIndicator: String {
        ReaderLogic.pageIndicator(index: pageIndex, count: pageCount, label: pageLabel)
    }

    var canRead: Bool {
        pageCount > 0 && attachedDocument?.isLocked == false
    }

    var canGoNext: Bool {
        canRead && (pageIndex ?? 0) < pageCount - 1
    }

    var canGoPrevious: Bool {
        canRead && (pageIndex ?? 0) > 0
    }

    var canPrint: Bool {
        canRead && printDisabledReason == nil
    }

    func attach(to view: PDFView, fileURL: URL?) {
        guard self.view !== view || attachedDocument !== view.document || self.fileURL != fileURL else { return }
        detach()
        self.view = view
        attachedDocument = view.document
        self.fileURL = fileURL
        restored = false
        view.displayMode = displayMode.pdfKitMode
        view.displaysAsBook = displaysAsBook
        find.attach(to: view)
        let center = NotificationCenter.default
        for name in [Notification.Name.PDFViewPageChanged, .PDFViewScaleChanged, .PDFViewChangedHistory] {
            center.addObserver(self, selector: #selector(viewChanged), name: name, object: view)
        }
        if let document = view.document {
            center.addObserver(self, selector: #selector(unlocked), name: .PDFDocumentDidUnlock, object: document)
        }
        observeScrollView()
        DispatchQueue.main.async { [weak self] in
            self?.observeScrollView()
            self?.restoreIfNeeded()
            self?.refresh()
        }
    }

    func detach() {
        persistenceTask?.cancel()
        persist()
        find.close()
        let names: [Notification.Name] = [
            .PDFViewPageChanged, .PDFViewScaleChanged, .PDFViewChangedHistory, .PDFDocumentDidUnlock,
            NSView.boundsDidChangeNotification,
        ]
        for name in names {
            NotificationCenter.default.removeObserver(self, name: name, object: nil)
        }
        observedClipView = nil
        pageIndex = nil
        pageCount = 0
        pageLabel = nil
        zoomPercent = 100
        canGoBack = false
        canGoForward = false
        printDisabledReason = nil
        currentOutlineID = nil
        indexedRoot = nil
        outline = []
        outlineDestinations.removeAll()
        view = nil
        attachedDocument = nil
    }

    @objc private func unlocked() {
        restoreIfNeeded()
        refresh()
    }

    @objc private func viewChanged() {
        guard !pageRefreshPending else { return }
        pageRefreshPending = true
        DispatchQueue.main.async { [weak self] in
            self?.pageRefreshPending = false
            self?.refreshPage()
            self?.schedulePersistence()
        }
    }

    @objc private func scrolled(_ notification: Notification) {
        guard let clip = notification.object as? NSClipView, clip === observedClipView else { return }
        // A history jump can change the visible page without changing PDFKit's top page.
        viewChanged()
    }

    func refresh() {
        guard let document = attachedDocument else { return }
        pageCount = document.pageCount
        let root = document.isLocked ? nil : document.outlineRoot
        if indexedRoot !== root {
            indexedRoot = root
            outline = ReaderOutlineNode.children(of: root) ?? []
            outlineDestinations = sectionIndex(for: outline, in: document)
        }
        printDisabledReason = document.isLocked ? "Unlock this PDF to print." :
            (document.allowsPrinting ? nil : "Printing is not allowed by this PDF’s permissions.")
        refreshPage()
    }

    private func refreshPage() {
        guard let document = attachedDocument, let view, view.document === document,
              let page = view.readingPage else { return }
        canGoBack = view.canGoBack
        canGoForward = view.canGoForward
        if view.scaleFactor.isFinite {
            zoomPercent = Int((view.scaleFactor * 100).rounded())
        }
        let index = document.index(for: page)
        pageIndex = index == NSNotFound ? nil : index
        pageLabel = page.label
        currentOutlineID = pageIndex.flatMap(section)
    }

    /// Find the last section starting on or before this page.
    private func section(forPage index: Int) -> ObjectIdentifier? {
        var low = 0
        var high = outlineDestinations.count
        while low < high {
            let middle = low + (high - low) / 2
            if outlineDestinations[middle].pageIndex <= index {
                low = middle + 1
            } else {
                high = middle
            }
        }
        return low == 0 ? nil : outlineDestinations[low - 1].id
    }

    /// Visit parents before children, so a subsection on the same page wins.
    private func sectionIndex(
        for nodes: [ReaderOutlineNode], in document: PDFDocument
    ) -> [(pageIndex: Int, id: ObjectIdentifier)] {
        var sections: [Int: ObjectIdentifier] = [:]
        func visit(_ nodes: [ReaderOutlineNode]) {
            for node in nodes {
                let destination = (node.item.action as? PDFActionGoTo)?.destination ?? node.item.destination
                if let page = destination?.page {
                    let index = document.index(for: page)
                    if index != NSNotFound {
                        sections[index] = node.id
                    }
                }
                if let children = node.children {
                    visit(children)
                }
            }
        }
        visit(nodes)
        return sections.map { (pageIndex: $0.key, id: $0.value) }.sorted { $0.pageIndex < $1.pageIndex }
    }

    private func observeScrollView() {
        guard let clip = view?.documentView?.enclosingScrollView?.contentView,
              clip !== observedClipView else { return }
        if let observedClipView {
            NotificationCenter.default.removeObserver(
                self, name: NSView.boundsDidChangeNotification, object: observedClipView
            )
        }
        observedClipView = clip
        clip.postsBoundsChangedNotifications = true
        NotificationCenter.default.addObserver(
            self, selector: #selector(scrolled(_:)), name: NSView.boundsDidChangeNotification, object: clip
        )
    }

    /// One cancellable annotation walk; callers can collect editable widgets alongside signature fields.
    static func scanSignatureFields(
        in document: PDFDocument,
        batchSize: Int = 16,
        batch: ([SignatureField]) -> Void = { _ in },
        visitPage: (PDFPage) -> Void = { _ in }
    ) async throws -> [SignatureField] {
        guard !document.isLocked else { return [] }
        var fields: [SignatureField] = []
        let stride = max(1, batchSize)
        for start in Swift.stride(from: 0, to: document.pageCount, by: stride) {
            try Task.checkCancellation()
            var found: [SignatureField] = []
            for index in start ..< min(start + stride, document.pageCount) {
                guard let page = document.page(at: index) else { continue }
                visitPage(page)
                found += page.annotations.filter(SigningFlowLogic.isSignatureField).map {
                    SignatureField(pageIndex: index, bounds: $0.bounds, name: $0.fieldName)
                }
            }
            fields += found
            batch(found)
            await Task.yield()
        }
        try Task.checkCancellation()
        return fields
    }

    func go(to index: Int) {
        guard let document = attachedDocument, (0 ..< document.pageCount).contains(index),
              let page = document.page(at: index) else { return }
        view?.go(to: page)
    }

    func turnPage(forward: Bool) {
        guard let view else { return }
        if let pageIndex, view.readingPage !== view.currentPage {
            go(to: pageIndex + (forward ? 1 : -1))
        } else if forward {
            view.goToNextPage(nil)
        } else {
            view.goToPreviousPage(nil)
        }
    }

    func follow(_ item: PDFOutline) {
        if let action = item.action {
            view?.perform(action)
        } else if let destination = item.destination {
            view?.go(to: destination)
        }
    }

    private func restoreIfNeeded() {
        guard !restored, let view, let document = attachedDocument, !document.isLocked else { return }
        restored = true
        isRestoring = true
        defer { isRestoring = false }
        guard let fileURL else { return }
        var store = ReadingPositionStore(data: defaults.data(forKey: Self.prefs))
        guard let position = store.position(for: fileURL, pageCount: document.pageCount),
              let page = document.page(at: position.pageIndex) else { return }
        view.layoutSubtreeIfNeeded()
        view.autoScales = position.scale == nil
        if let scale = position.scale {
            view.scaleFactor = ZoomState.clampedScale(scale)
        }
        view.go(to: PDFDestination(page: page, at: CGPoint(x: position.x, y: position.y)))
    }

    private func schedulePersistence() {
        guard restored, !isRestoring else { return }
        persistenceTask?.cancel()
        persistenceTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            self?.persist()
        }
    }

    func persist() {
        guard restored, !isRestoring, let fileURL, let view, let document = attachedDocument,
              view.document === document, !document.isLocked, let destination = view.currentDestination,
              let page = destination.page else { return }
        let position = ReadingPosition(
            pageIndex: document.index(for: page),
            x: destination.point.x,
            y: destination.point.y,
            scale: view.autoScales ? nil : view.scaleFactor
        )
        guard position.pageIndex != NSNotFound else { return }
        var store = ReadingPositionStore(data: defaults.data(forKey: Self.prefs))
        store.save(position, for: fileURL)
        if let data = try? store.encoded() {
            defaults.set(data, forKey: Self.prefs)
        }
    }
}

extension PDFView {
    /// History restores the page at the top of the viewport, sometimes just a thin strip of
    /// the previous page. Use the dominant page for both the indicator and stamp placement.
    var readingPage: PDFPage? {
        guard let current = currentPage, displayMode == .singlePageContinuous,
              !bounds.isEmpty else { return currentPage }
        let currentRect = convert(current.bounds(for: displayBox), from: current)
        guard currentRect.intersection(bounds).height < bounds.height / 2,
              let middle = page(for: CGPoint(x: bounds.midX, y: bounds.midY), nearest: true),
              middle !== current else { return current }
        let middleRect = convert(middle.bounds(for: displayBox), from: middle)
        return middleRect.intersection(bounds).height > bounds.height / 2 ? middle : current
    }
}

struct ReaderOutlineNode: Identifiable {
    let item: PDFOutline
    var id: ObjectIdentifier {
        ObjectIdentifier(item)
    }

    let children: [ReaderOutlineNode]?

    static func children(of item: PDFOutline?) -> [ReaderOutlineNode]? {
        guard let item, item.numberOfChildren > 0 else { return nil }
        return (0 ..< item.numberOfChildren).compactMap { index in
            item.child(at: index).map { ReaderOutlineNode(item: $0, children: children(of: $0)) }
        }
    }
}
