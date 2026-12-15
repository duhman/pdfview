import AppKit
@preconcurrency import Quartz

/// Keyboard activation of the form field Next/Previous Form Field moved to: checkboxes and radio
/// buttons toggle, pop-ups and lists open a menu of their choices, text fields start editing.
extension PDFKitView.Coordinator {
    struct FormNavigationEntry {
        let widget: PDFAnnotation
        let page: PDFPage
        let field: FormFieldNavigation.Field

        var id: ObjectIdentifier {
            ObjectIdentifier(widget)
        }
    }

    func navigationEntries(
        from widgets: [PDFAnnotation], in document: PDFDocument
    ) -> [FormNavigationEntry] {
        let entries = widgets.compactMap { widget -> FormNavigationEntry? in
            guard let page = widget.page else { return nil }
            let pageIndex = document.index(for: page)
            guard pageIndex != NSNotFound else { return nil }
            return FormNavigationEntry(
                widget: widget,
                page: page,
                field: FormFieldNavigation.Field(
                    pageIndex: pageIndex,
                    bounds: widget.bounds,
                    name: FormFieldNavigation.name(of: widget),
                    kind: FormFieldNavigation.kind(of: widget)
                )
            )
        }
        return entries.sorted { FormFieldNavigation.readingOrder($0.field, $1.field) }
    }

    private func nextFormFieldPosition(forward: Bool) -> Int? {
        var position = lastFormFieldPosition
        for _ in formNavigation.indices {
            guard let index = FormFieldNavigation.adjacentPosition(
                after: position, count: formNavigation.count, forward: forward
            ) else { break }
            position = index
            // Read-only state can change after the initial scan, so keep skipping it at navigation time.
            let entry = formNavigation[index]
            if entry.widget.page === entry.page, !entry.widget.isReadOnly {
                return index
            }
        }
        return nil
    }

    private func currentFormNavigationEntry() -> FormNavigationEntry? {
        guard let lastFormFieldPosition, formNavigation.indices.contains(lastFormFieldPosition) else { return nil }
        let entry = formNavigation[lastFormFieldPosition]
        guard lastFormFieldID == entry.id, entry.widget.page === entry.page else { return nil }
        return entry
    }

    private func startEditing(_ entry: FormNavigationEntry) {
        let generation = formFieldActivationGeneration
        DispatchQueue.main.async { [weak self, weak pdfView] in
            guard let self, formFieldActivationGeneration == generation, lastFormFieldID == entry.id,
                  entry.widget.page === entry.page, !entry.widget.isReadOnly else { return }
            pdfView?.clickWidget(entry.widget, on: entry.page)
        }
    }

    /// Reveals the next (or previous) editable widget and starts editing it when it is a text field.
    /// Returns what VoiceOver should say, or nil when the document has no editable form fields.
    func moveToFormField(forward: Bool) -> String? {
        guard let pdfView, let position = nextFormFieldPosition(forward: forward) else { return nil }
        let entry = selectFormField(at: position)
        pdfView.go(to: entry.widget.bounds.insetBy(dx: -40, dy: -40), on: entry.page)
        // A text field gets the keyboard itself; any other field takes Space and Return from here.
        acceptsFormFieldKeys = entry.field.kind != .text
        if entry.field.kind == .text {
            // Once it has scrolled into view.
            startEditing(entry)
        } else if pdfView.window?.firstResponder !== pdfView {
            // Ends any text edit (committing it) so Space and Return reach `handleFormFieldKey`
            // instead of typing into the text field the user just left.
            pdfView.window?.makeFirstResponder(pdfView)
        }
        return FormFieldNavigation.announcement(
            for: entry.field,
            state: FormFieldNavigation.spokenState(of: entry.widget)
        )
    }

    /// The scanned widget Next/Previous Form Field last moved to.
    private var currentFormField: (widget: PDFAnnotation, page: PDFPage, pageIndex: Int)? {
        guard let entry = currentFormNavigationEntry() else { return nil }
        return (entry.widget, entry.page, entry.field.pageIndex)
    }

    /// Changes the current field, or says why it cannot. Nil when nothing needs saying (a choice
    /// menu closed without a choice).
    func activateFormField() -> FormFieldActivation? {
        guard let (widget, page, _) = currentFormField else {
            return .unavailable(FormFieldNavigation.noFieldChosenNotice)
        }
        let kind = FormFieldNavigation.kind(of: widget)
        let name = FormFieldNavigation.name(of: widget)
        pdfView?.go(to: widget.bounds.insetBy(dx: -40, dy: -40), on: page)
        switch FormFieldNavigation.activation(kind: kind, isReadOnly: widget.isReadOnly) {
        case .toggle:
            widget.buttonWidgetState = widget.buttonWidgetState == .onState ? .offState : .onState
        case .select:
            // Turning one radio button on turns the others in its group off.
            let group = (formScan?.widgets ?? []).filter {
                $0 !== widget && $0.fieldName == widget.fieldName && FormFieldNavigation.kind(of: $0) == .radioButton
            }
            for sibling in group {
                sibling.buttonWidgetState = .offState
            }
            widget.buttonWidgetState = .onState
        case .choose:
            return chooseValue(for: widget, on: page)
        case .edit:
            // Once it has scrolled into view, as Next Form Field does.
            guard let entry = currentFormNavigationEntry(), entry.widget === widget else { return nil }
            startEditing(entry)
            return .changed("Editing \(name ?? "text field")")
        case .unavailable:
            return .unavailable(FormFieldNavigation.unavailableMessage(name: name, kind: kind))
        }
        return didChange(widget, on: page)
    }

    /// Sets a pop-up or list field's value, as picking it from its menu does.
    func apply(choice: String, to widget: PDFAnnotation) -> FormFieldActivation? {
        widget.widgetStringValue = choice
        return widget.page.flatMap { didChange(widget, on: $0) }
    }

    /// Runs the activation and reports it: VoiceOver reads a change, the banner shows why not.
    func performFormFieldActivation() {
        switch activateFormField() {
        case let .changed(message)?:
            StampAccessibility.announce(message, in: pdfView?.window)
        case let .unavailable(message)?:
            parent.onNotice(message)
        case nil:
            break
        }
    }

    /// Space or Return activates the field just moved to; any other key gives them back to PDFKit.
    func handleFormFieldKey(_ event: NSEvent) -> Bool {
        let isActivationKey = [49, 36, 76].contains(event.keyCode)
            && event.modifierFlags.isDisjoint(with: [.command, .option, .control, .shift])
        guard isActivationKey, acceptsFormFieldKeys, !stampOwnsArrowKeys else {
            acceptsFormFieldKeys = false
            return false
        }
        performFormFieldActivation()
        return true
    }

    private func didChange(_ widget: PDFAnnotation, on page: PDFPage) -> FormFieldActivation {
        pdfView?.annotationsChanged(on: page)
        checkFormValues()
        return .changed(FormFieldNavigation.changeAnnouncement(
            name: FormFieldNavigation.name(of: widget),
            kind: FormFieldNavigation.kind(of: widget),
            state: FormFieldNavigation.spokenState(of: widget)
        ))
    }

    /// PDFKit has no API to open a choice widget, so its choices are offered in a native menu at the field.
    private func chooseValue(for widget: PDFAnnotation, on page: PDFPage) -> FormFieldActivation? {
        let choices = widget.choices ?? []
        guard let pdfView, !choices.isEmpty else {
            return .unavailable("\(FormFieldNavigation.name(of: widget) ?? "This field") has no choices.")
        }
        let picker = ChoicePicker()
        let menu = NSMenu()
        for choice in choices {
            let item = NSMenuItem(title: choice, action: #selector(ChoicePicker.pick(_:)), keyEquivalent: "")
            item.target = picker
            item.state = choice == widget.widgetStringValue ? .on : .off
            menu.addItem(item)
        }
        let origin = pdfView.convert(CGPoint(x: widget.bounds.minX, y: widget.bounds.minY), from: page)
        menu.popUp(positioning: menu.items.first { $0.state == .on }, at: origin, in: pdfView)
        return picker.choice.flatMap { apply(choice: $0, to: widget) }
    }
}

/// Receives the menu item a choice menu's user picked.
@MainActor
private final class ChoicePicker: NSObject {
    private(set) var choice: String?

    @objc
    func pick(_ sender: NSMenuItem) {
        choice = sender.title
    }
}
