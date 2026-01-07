import SwiftUI

struct NotesList: View {
    @EnvironmentObject var dataStore: DataStore
    
    var body: some View {
        Group {
            if let project = dataStore.selectedProject {
                List(selection: $dataStore.selectedNote) {
                    if let notes = dataStore.getNotesForProject(project) {
                        ForEach(notes) { note in
                            NoteRowView(note: note)
                                .tag(note)
                        }
                    }
                }
                .navigationTitle(project.name)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button(action: {
                            dataStore.createNote(title: "Untitled Note", project: project)
                        }) {
                            Image(systemName: "square.and.pencil")
                        }
                    }
                }
                .contextMenu(forSelectionType: Note.self) { notes in
                    if let note = notes.first {
                        Button("Delete", role: .destructive) {
                            dataStore.deleteNote(note)
                        }
                    }
                }
            } else {
                ContentUnavailableView(
                    "No Project Selected",
                    systemImage: "folder",
                    description: Text("Select a project from the sidebar")
                )
            }
        }
    }
}

struct NoteRowView: View {
    let note: Note
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(note.title)
                .font(.headline)
            
            Text(previewText)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            Text(note.modifiedAt, style: .relative)
                .font(.caption)
                // .foregroundColor(.tertiary)
        }
        .padding(.vertical, 4)
    }
    
    private var previewText: String {
        // Strip markdown and get first line
        let content = note.content
            .replacingOccurrences(of: "#", with: "")
            .replacingOccurrences(of: "*", with: "")
            .replacingOccurrences(of: "_", with: "")
            .replacingOccurrences(of: "`", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        return content.components(separatedBy: .newlines)
            .first(where: { !$0.isEmpty }) ?? "No content"
    }
}

#Preview {
    NavigationSplitView {
        Text("Sidebar")
    } content: {
        NotesList()
            .environmentObject(DataStore())
    } detail: {
        Text("Detail")
    }
}
