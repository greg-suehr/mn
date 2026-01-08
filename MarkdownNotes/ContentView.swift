import SwiftUI

struct ContentView: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    
    var body: some View {
        NavigationSplitView(
            columnVisibility: $columnVisibility,
            sidebar: {
                ProjectSidebar()
                    .frame(minWidth: 200)
            },
            content: {
                NotesList()
                    .frame(minWidth: 250)
            },
            detail: {
                NoteEditor()
                    .frame(minWidth: 400)
            }
        )
        .navigationSplitViewStyle(.balanced)
    }
}

#Preview {
    ContentView()
        .environmentObject(DataStore())
}
