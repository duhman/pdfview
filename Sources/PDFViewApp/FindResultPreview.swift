import Foundation
@preconcurrency import Quartz

/// Built only for visible results. Keep surrounding text on the page and out of restricted PDFs.
struct FindResultPreview: Equatable {
    let page: String
    var before = ""
    var match = ""
    var after = ""

    init?(selection: PDFSelection, document: PDFDocument) {
        guard let firstPage = selection.pages.first, firstPage.document === document else { return nil }
        let index = document.index(for: firstPage)
        guard index != NSNotFound else { return nil }
        let number = String(index + 1)
        if let label = firstPage.label, !label.isEmpty, label != number {
            page = "Page \(label) (\(number))"
        } else {
            page = "Page \(number)"
        }

        guard document.allowsCopying, selection.numberOfTextRanges(on: firstPage) > 0 else { return }
        let range = selection.range(at: 0, on: firstPage)
        let count = firstPage.numberOfCharacters
        guard range.location >= 0, range.location < count, range.length > 0,
              range.length <= count - range.location else { return }
        let pageMatch = firstPage.selection(for: range)?.string ?? ""
        match = pageMatch.components(separatedBy: .newlines).joined(separator: " ")

        // PDFKit strips a newline at the edge of a selection. Taking separate slices on
        // either side of the match can glue unrelated lines together. Read its own line.
        let bounds = selection.bounds(for: firstPage)
        guard !bounds.isEmpty,
              let line = firstPage.selectionForLine(at: CGPoint(x: bounds.midX, y: bounds.midY)),
              line.numberOfTextRanges(on: firstPage) > 0, let text = line.string else { return }
        let start = line.range(at: 0, on: firstPage).location
        guard start >= 0, start <= range.location else { return }
        // The text range of a final word can include the following newline.
        let relative = NSRange(location: range.location - start, length: pageMatch.utf16.count)
        guard let hit = Range(relative, in: text), text[hit] == pageMatch else { return }

        let leading = text[..<hit.lowerBound]
        let trailing = text[hit.upperBound...]
        before = leading.count > 26 ? "…" + leading.suffix(26) : String(leading)
        after = trailing.count > 56 ? trailing.prefix(56) + "…" : String(trailing)
    }
}
