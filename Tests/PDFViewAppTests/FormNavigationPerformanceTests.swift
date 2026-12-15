import AppKit
@preconcurrency import Quartz
import Testing
@testable import PDFViewApp

private final class MetadataTrackingWidget: PDFAnnotation {
    private(set) var nameReads = 0

    override var fieldName: String? {
        get {
            nameReads += 1
            return super.fieldName
        }
        set { super.fieldName = newValue }
    }
}

@MainActor
@Test func formNavigationCachesReadingOrderAndKeepsCheckingReadOnlyState() async throws {
    let document = try ExportFixture.document()
    let page = try #require(document.page(at: 0))
    let first = textWidget(named: "First", at: CGRect(x: 40, y: 600, width: 140, height: 24))
    let middle = textWidget(named: "Middle", at: CGRect(x: 40, y: 500, width: 140, height: 24))
    let last = textWidget(named: "Last", at: CGRect(x: 40, y: 400, width: 140, height: 24))
    [first, middle, last].forEach(page.addAnnotation)

    let recorder = StateRecorder()
    let coordinator = makeRepresentable(document: document, recorder: recorder).makeCoordinator()
    let pdfView = SigningPDFView(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
    coordinator.attach(to: pdfView)
    pdfView.document = document
    coordinator.documentDidChange(document)
    for _ in 0 ..< 200 where recorder.states.last?.formValues == nil {
        await Task.yield()
    }
    try #require(recorder.states.last?.formValues != nil)

    #expect(coordinator.moveToFormField(forward: true) == "First, text field, page 1")
    // A field that becomes read-only after scanning is still skipped without rebuilding or resorting the cache.
    middle.isReadOnly = true
    #expect(coordinator.moveToFormField(forward: true) == "Last, text field, page 1")
    #expect(coordinator.lastFormFieldID == ObjectIdentifier(last))

    // The deferred editor request for First cannot win after the user immediately advances to Last.
    for _ in 0 ..< 3 {
        await Task.yield()
    }
    #expect(coordinator.lastFormFieldID == ObjectIdentifier(last))
}

@MainActor
@Test func aLargeFormMovesThroughCachedFieldsWithoutRepeatedSorting() async throws {
    let document = try ExportFixture.document()
    let page = try #require(document.page(at: 0))
    let fieldCount = 1500
    var widgets: [MetadataTrackingWidget] = []
    for index in 0 ..< fieldCount {
        let column = index % 20
        let row = index / 20
        let widget = MetadataTrackingWidget(
            bounds: CGRect(x: CGFloat(column * 18), y: CGFloat(700 - row * 18), width: 14, height: 14),
            forType: .widget,
            withProperties: nil
        )
        widget.widgetFieldType = .button
        widget.widgetControlType = .checkBoxControl
        widget.fieldName = "Field \(index)"
        page.addAnnotation(widget)
        widgets.append(widget)
    }

    let recorder = StateRecorder()
    let coordinator = makeRepresentable(document: document, recorder: recorder).makeCoordinator()
    let pdfView = SigningPDFView(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
    coordinator.attach(to: pdfView)
    pdfView.document = document
    coordinator.documentDidChange(document)
    for _ in 0 ..< 1000 where recorder.states.last?.formValues == nil {
        await Task.yield()
    }
    try #require(recorder.states.last?.formValues != nil)
    let before = widgets.reduce(0) { $0 + $1.nameReads }
    for _ in 0 ..< fieldCount {
        _ = coordinator.moveToFormField(forward: true)
    }
    #expect(try coordinator.lastFormFieldID == ObjectIdentifier(#require(widgets.last)))
    // PDFKit may read the active field more than once. A full walk per move would read 2.25 million names.
    let additionalReads = widgets.reduce(0) { $0 + $1.nameReads } - before
    #expect(additionalReads <= fieldCount * 8)
}

@MainActor
private func textWidget(named name: String, at bounds: CGRect) -> PDFAnnotation {
    let widget = PDFAnnotation(bounds: bounds, forType: .widget, withProperties: nil)
    widget.widgetFieldType = .text
    widget.fieldName = name
    return widget
}
