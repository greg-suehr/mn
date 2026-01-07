import SwiftUI

@main
struct MarkdownNotesApp: App {
    @StateObject private var dataStore = DataStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(dataStore)
                .frame(minWidth: 900, minHeight: 600)
        }
        .commands {
            CommandGroup(after: .newItem) {
                Button("New Project") {
                    dataStore.createProject(name: "New Project", parent: nil)
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])
                
                Button("New Note") {
                    if let project = dataStore.selectedProject {
                        dataStore.createNote(title: "Untitled Note", project: project)
                    }
                }
                .keyboardShortcut("n", modifiers: .command)
            }
        }
    }
}
