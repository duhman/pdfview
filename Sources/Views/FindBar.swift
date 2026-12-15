import SwiftUI

struct FindBar: View {
    @Bindable var find: FindController
    let onEscape: () -> Void

    /// What VoiceOver hears when the result changes: nothing while matches are still arriving, then
    /// the count, then the position after each Next or Previous.
    nonisolated static func announcement(for state: FindState) -> String? {
        guard !state.query.isEmpty, !state.isSearching else { return nil }
        guard let index = state.currentIndex, !state.isEmpty else { return "No matches" }
        return "Match \(index + 1) of \(state.count)"
    }

    var body: some View {
        HStack(spacing: 8) {
            Toggle(isOn: $find.showsResults) {
                Label("Results", systemImage: "list.bullet")
            }
            .toggleStyle(.button)
            .help(find.showsResults ? "Hide search results" : "Show search results in the sidebar")

            FindField(find: find, onEscape: onEscape)
                .frame(minWidth: 120, maxWidth: .infinity)
            Toggle("Aa", isOn: $find.matchesCase)
                .toggleStyle(.button)
                .accessibilityLabel("Match case")
                .help("Match uppercase and lowercase letters exactly")

            // Reserve space for progress so typing never changes the width of the field.
            Text(find.state.statusText)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(minWidth: 90)
                .padding(.leading, 14)
                .overlay(alignment: .leading) {
                    if find.state.isSearching, !find.state.isEmpty {
                        ProgressView().controlSize(.mini)
                    }
                }
                .accessibilityLabel("Find matches")
                .accessibilityValue(find.state.statusText)
                .accessibilityHidden(find.state.query.isEmpty)

            ControlGroup {
                Button { find.advance(backwards: true) } label: {
                    Label("Previous Match", systemImage: "chevron.up")
                }
                .help("Previous Match (⇧⌘G)")
                Button { find.advance() } label: {
                    Label("Next Match", systemImage: "chevron.down")
                }
                .help("Next Match (⌘G)")
            }
            .labelStyle(.iconOnly)
            .fixedSize()
            .disabled(find.state.isEmpty)
            Button("Done", action: onEscape)
                .help("Close Find (Esc)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.bar)
        .overlay(alignment: .bottom) { Divider() }
        .onChange(of: Self.announcement(for: find.state)) { _, message in
            if let message, let window = find.window, window.isKeyWindow {
                StampAccessibility.announce(message, in: window, priority: .medium)
            }
        }
        .onExitCommand(perform: onEscape)
    }
}

/// SwiftUI can deliver onAppear before the field is in the responder chain. Hand the request
/// to the actual field editor once the window has installed it, including on repeated Command-F.
private struct FindField: NSViewRepresentable {
    let find: FindController
    let onEscape: () -> Void

    func makeNSView(context _: Context) -> DocumentSearchField {
        let field = DocumentSearchField()
        field.placeholderString = "Find in document"
        field.setAccessibilityLabel("Find in document")
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.delegate = field
        field.target = field
        field.action = #selector(DocumentSearchField.queryChanged)
        field.sendsSearchStringImmediately = true
        return field
    }

    func updateNSView(_ field: DocumentSearchField, context _: Context) {
        field.find = find
        field.onEscape = onEscape
        if field.stringValue != find.state.query, field.currentEditor() == nil {
            field.stringValue = find.state.query
        }
        field.requestFocus(find.focusRequest)
    }
}

final class DocumentSearchField: NSSearchField, NSSearchFieldDelegate {
    weak var find: FindController?
    var onEscape: (() -> Void)?
    private var lastRequest: Int?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let find, window != nil {
            requestFocus(find.focusRequest)
        }
    }

    func requestFocus(_ request: Int) {
        guard lastRequest != request, find?.isVisible == true, let window else { return }
        // A key event may already be queued behind Command-F. Waiting another turn
        // can send it to the document or append it before we select the old query.
        lastRequest = request
        if window.makeFirstResponder(self) {
            selectText(nil)
        }
    }

    @objc func queryChanged() {
        guard let find, find.state.query != stringValue else { return }
        find.search(stringValue, asYouType: true)
    }

    func control(
        _: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector
    ) -> Bool {
        guard !textView.hasMarkedText() else { return false }
        switch commandSelector {
        case #selector(NSResponder.cancelOperation(_:)):
            onEscape?()
        case #selector(NSResponder.insertNewline(_:)), #selector(NSResponder.insertNewlineIgnoringFieldEditor(_:)):
            find?.advance(backwards: NSApp.currentEvent?.modifierFlags.contains(.shift) == true)
        default:
            return false
        }
        return true
    }
}
