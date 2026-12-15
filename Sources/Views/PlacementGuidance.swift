import SwiftUI

/// The reveal button only navigates. Placing a stamp always needs a separate click or command.
struct PlacementGuidance: View {
    let kind: StampKind
    let mode: SigningMode
    let dateText: String?
    let field: SignatureField?
    let reveal: (SignatureField) -> Void

    var body: some View {
        Label {
            Text(prompt).fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: symbol).foregroundStyle(Color.accentColor)
        }
        .help(help)

        if let field {
            Button("Show Field on Page \(field.pageIndex + 1)") { reveal(field) }
                .fixedSize()
                .accessibilityHint("Reveals the empty signature field without adding a stamp.")
                .help("Scroll to the empty signature field without adding a stamp")
        }
    }

    private var prompt: String {
        if mode == .fieldPlacement, field == nil {
            return StampWorkflow.allFieldsFilledAnnouncement
        }
        let target = mode == .fieldPlacement ? "a field" : "the page"
        return switch kind {
        case .signature: "Click \(target) to sign."
        case .initials: "Click \(target) to add initials."
        case .date: "Click \(target) to add \(dateText ?? "today’s date")."
        }
    }

    private var symbol: String {
        switch kind {
        case .signature: "signature"
        case .initials: "textformat"
        case .date: "calendar"
        }
    }

    private var help: String {
        let detail = SigningFlowLogic.statusText(mode: mode, kind: kind)
        if let extra = SigningFlowLogic.statusHelp(kind: kind) {
            return "\(detail) \(extra)"
        }
        return detail
    }
}
