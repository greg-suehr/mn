import SwiftUI

struct ContentView: View {
    @EnvironmentObject var dataStore: DataStore
    
    var body: some View {
        NavigationSplitView(
            columnVisibility: .constant(.all),
            sidebar: {
                ProjectSidebar()
            },
            content: {
                NotesList()
            },
            detail: {
                NoteEditor()
            }
        )
    }
}

#Preview {
    ContentView()
        .environmentObject(DataStore())
}
