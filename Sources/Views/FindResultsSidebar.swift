import SwiftUI

struct FindResultsSidebar: View {
    let find: FindController

    var body: some View {
        if find.state.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.title2).accessibilityHidden(true)
                Text(find.state.query.isEmpty ? "Enter a search term" : find.state.statusText)
                    .font(.callout)
            }
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            let count = find.state.count
            ScrollViewReader { proxy in
                List(selection: selection) {
                    ForEach(0 ..< count, id: \.self) { index in
                        FindResultRow(find: find, index: index)
                            .tag(index)
                    }
                }
                .listStyle(.sidebar)
                .scrollContentBackground(.hidden)
                .accessibilityLabel("Search results")
                .onChange(of: find.state.currentIndex, initial: true) { _, index in
                    if let index {
                        proxy.scrollTo(index)
                    }
                }
            }
            .id(find.state.generation)
        }
    }

    private var selection: Binding<Int?> {
        let generation = find.state.generation
        return Binding(
            get: { find.state.currentIndex },
            set: { index in
                if let index, find.state.generation == generation {
                    find.select(index)
                }
            }
        )
    }
}

private struct FindResultRow: View {
    let find: FindController
    let index: Int

    var body: some View {
        // A List needs one unconditional row per result. A top-level conditional makes
        // SwiftUI extract text for every match just to determine its row count.
        VStack(alignment: .leading, spacing: 3) {
            if let preview = find.preview(at: index) {
                Text(preview.page)
                    .font(.callout.weight(.semibold))
                    .monospacedDigit()
                if !preview.match.isEmpty {
                    Text("\(preview.before)\(Text(preview.match).bold())\(preview.after)")
                        .font(.callout)
                        .lineLimit(3)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
