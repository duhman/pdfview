import SwiftUI

struct ReaderCommandActions {
    var reader: ReaderController
    var isBusy: Bool
    var printDocument: () -> Void
    var pageSetup: () -> Void
    var hasFormFields = false
    var moveToFormField: (_ forward: Bool) -> Void = { _ in }
    var activateFormField: () -> Void = {}
}

private struct ReaderCommandActionsKey: FocusedValueKey {
    typealias Value = ReaderCommandActions
}

extension FocusedValues {
    var readerActions: ReaderCommandActions? {
        get { self[ReaderCommandActionsKey.self] }
        set { self[ReaderCommandActionsKey.self] = newValue }
    }
}

struct ReaderCommands: Commands {
    @FocusedValue(\.readerActions) private var actions
    private var reader: ReaderController? {
        actions?.reader
    }

    var body: some Commands {
        CommandGroup(replacing: .sidebar) {
            Button(reader?.showsSidebar == true ? "Hide Sidebar" : "Show Sidebar") {
                reader?.toggleSidebar()
            }
            .keyboardShortcut(MenuShortcuts.toggleSidebar)
            .disabled(reader?.canRead != true)
        }
        CommandGroup(after: .toolbar) {
            Picker("Page Layout", selection: Binding(
                get: { reader?.displayMode ?? .singleContinuous },
                set: { reader?.displayMode = $0 }
            )) {
                ForEach(ReaderDisplayMode.allCases) { mode in Text(mode.rawValue).tag(mode) }
            }
            .pickerStyle(.inline)
            .disabled(reader == nil)
            Toggle("Show Cover Page Separately", isOn: Binding(
                get: { reader?.displaysAsBook ?? false }, set: { reader?.displaysAsBook = $0 }
            ))
            .disabled(reader?.displayMode.supportsCover != true)
        }
        CommandMenu("Go") { navigationItems }
        CommandGroup(after: .textEditing) { findItems }
        // Replacing .printItem removes the standard Page Setup… too, so it is put back here.
        CommandGroup(replacing: .printItem) {
            Button("Page Setup…") { actions?.pageSetup() }
                .keyboardShortcut(MenuShortcuts.pageSetup)
                .disabled(actions == nil)
            Button("Print…") { actions?.printDocument() }
                .keyboardShortcut(MenuShortcuts.print)
                .disabled(reader?.canPrint != true || actions?.isBusy == true)
            if let reason = reader?.printDisabledReason {
                Text(reason)
            }
        }
    }

    @ViewBuilder private var navigationItems: some View {
        Button("Back") { reader?.view?.goBack(nil) }
            .keyboardShortcut(MenuShortcuts.back)
            .disabled(reader?.canGoBack != true)
        Button("Forward") { reader?.view?.goForward(nil) }
            .keyboardShortcut(MenuShortcuts.forward)
            .disabled(reader?.canGoForward != true)
        Divider()
        Button("Next Page") { reader?.turnPage(forward: true) }
            .keyboardShortcut(MenuShortcuts.nextPage)
            .disabled(reader?.canGoNext != true)
        Button("Previous Page") { reader?.turnPage(forward: false) }
            .keyboardShortcut(MenuShortcuts.previousPage)
            .disabled(reader?.canGoPrevious != true)
        Button("First Page") { reader?.view?.goToFirstPage(nil) }
            .keyboardShortcut(MenuShortcuts.firstPage)
            .disabled(reader?.canRead != true)
        Button("Last Page") { reader?.view?.goToLastPage(nil) }
            .keyboardShortcut(MenuShortcuts.lastPage)
            .disabled(reader?.canRead != true)
        Divider()
        // Enabled whenever a document is open: with no field to move to, the banner says why instead of a beep.
        Button("Next Form Field") { actions?.moveToFormField(true) }
            .keyboardShortcut(MenuShortcuts.nextFormField)
            .disabled(actions == nil)
        Button("Previous Form Field") { actions?.moveToFormField(false) }
            .keyboardShortcut(MenuShortcuts.previousFormField)
            .disabled(actions == nil)
        // Space or Return does the same on a field just moved to, unless it is a text field.
        Button("Activate Form Field") { actions?.activateFormField() }
            .keyboardShortcut(MenuShortcuts.activateFormField)
            .disabled(reader?.canRead != true || actions?.hasFormFields != true)
        Divider()
        Button("Go to Page…") { reader?.showGoToPage = true }
            .keyboardShortcut(MenuShortcuts.goToPage)
            .disabled(reader?.canRead != true)
    }

    @ViewBuilder private var findItems: some View {
        Button("Find…") { reader?.find.show() }
            .keyboardShortcut(MenuShortcuts.find)
            .disabled(reader?.canRead != true)
        Button("Find Next") { reader?.find.advance() }
            .keyboardShortcut(MenuShortcuts.findNext)
            .disabled(reader?.find.state.isEmpty == true || reader == nil)
        Button("Find Previous") { reader?.find.advance(backwards: true) }
            .keyboardShortcut(MenuShortcuts.findPrevious)
            .disabled(reader?.find.state.isEmpty == true || reader == nil)
    }
}
