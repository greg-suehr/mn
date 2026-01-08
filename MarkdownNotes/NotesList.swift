import SwiftUI

struct NotesList: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var searchText = ""
    @State private var sortOrder: NoteSortOrder = .modifiedDate
    @State private var showingSortMenu = false
    
    var body: some View {
        Group {
            if let project = dataStore.selectedProject {
                VStack(spacing: 0) {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Search notes...", text: $searchText)
                            .textFieldStyle(.plain)
                        
                        if !searchText.isEmpty {
                            Button(action: { searchText = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(8)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(8)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    
                    Divider()
                    
                    if filteredNotes.isEmpty {
                        ContentUnavailableView {
                            Label(searchText.isEmpty ? "No Notes" : "No Results", systemImage: searchText.isEmpty ? "doc.text" : "magnifyingglass")
                        } description: {
                            Text(searchText.isEmpty ? "Create a new note to get started" : "Try a different search term")
                        } actions: {
                            if searchText.isEmpty {
                                Button("New Note") {
                                    dataStore.createNote(title: "Untitled Note", project: project)
                                }
                            }
                        }
                    } else {
                        List(selection: $dataStore.selectedNote) {
                            ForEach(filteredNotes) { note in
                                NoteRowView(note: note, searchText: searchText)
                                    .tag(note)
                            }
                            .onDelete(perform: deleteNotes)
                        }
                        .listStyle(.inset)
                    }
                }
                .navigationTitle(project.name)
                .toolbar {
                    ToolbarItemGroup(placement: .primaryAction) {
                        Menu {
                            Picker("Sort By", selection: $sortOrder) {
                                ForEach(NoteSortOrder.allCases, id: \.self) { order in
                                    Label(order.displayName, systemImage: order.icon)
                                        .tag(order)
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                        }
                        .help("Sort notes")
                        
                        Button(action: {
                            dataStore.createNote(title: "Untitled Note", project: project)
                        }) {
                            Image(systemName: "square.and.pencil")
                        }
                        .help("New Note (⌥⌘N)")
                    }
                }
                .contextMenu(forSelectionType: Note.self) { notes in
                    if let note = notes.first {
                        Button {
                            duplicateNote(note)
                        } label: {
                            Label("Duplicate", systemImage: "doc.on.doc")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive) {
                            dataStore.deleteNote(note)
                        } label: {
                            Label("Delete", systemImage: "trash")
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
    
    private var filteredNotes: [Note] {
        guard let project = dataStore.selectedProject,
              let notes = dataStore.getNotesForProject(project) else {
            return []
        }
        
        var result = notes
        
        if !searchText.isEmpty {
            let lowercasedSearch = searchText.lowercased()
            result = result.filter { note in
                note.title.lowercased().contains(lowercasedSearch) ||
                note.content.lowercased().contains(lowercasedSearch)
            }
        }
        
        switch sortOrder {
        case .modifiedDate:
            result.sort { $0.modifiedAt > $1.modifiedAt }
        case .createdDate:
            result.sort { $0.createdAt > $1.createdAt }
        case .title:
            result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
        
        return result
    }
    
    private func deleteNotes(at offsets: IndexSet) {
        for index in offsets {
            let note = filteredNotes[index]
            dataStore.deleteNote(note)
        }
    }
    
    private func duplicateNote(_ note: Note) {
        guard let project = dataStore.selectedProject else { return }
        let newNote = Note(
            title: "\(note.title) (Copy)",
            content: note.content,
            projectId: project.id
        )
        dataStore.notes.append(newNote)
        dataStore.selectedNote = newNote
    }
}

enum NoteSortOrder: String, CaseIterable {
    case modifiedDate = "modified"
    case createdDate = "created"
    case title = "title"
    
    var displayName: String {
        switch self {
        case .modifiedDate: return "Date Modified"
        case .createdDate: return "Date Created"
        case .title: return "Title"
        }
    }
    
    var icon: String {
        switch self {
        case .modifiedDate: return "clock"
        case .createdDate: return "calendar"
        case .title: return "textformat"
        }
    }
}

struct NoteRowView: View {
    let note: Note
    var searchText: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if searchText.isEmpty {
                Text(note.title)
                    .font(.headline)
                    .lineLimit(1)
            } else {
                highlightedText(note.title, highlight: searchText)
                    .font(.headline)
                    .lineLimit(1)
            }
            
            Text(previewText)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack(spacing: 8) {
                Image(systemName: "clock")
                    .font(.caption2)
                Text(note.modifiedAt, style: .relative)
                
                Text("•")
                
                Text("\(wordCount) words")
            }
            .font(.caption)
            //.foregroundColor(.tertiary)
        }
        .padding(.vertical, 4)
    }
    
    private var previewText: String {
        let content = note.content
            .replacingOccurrences(of: "#", with: "")
            .replacingOccurrences(of: "*", with: "")
            .replacingOccurrences(of: "_", with: "")
            .replacingOccurrences(of: "`", with: "")
            .replacingOccurrences(of: ">", with: "")
            .replacingOccurrences(of: "[", with: "")
            .replacingOccurrences(of: "]", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        let lines = content.components(separatedBy: .newlines)
            .filter { !$0.isEmpty }
        
        return lines.prefix(2).joined(separator: " ").isEmpty ? "No content" : lines.prefix(2).joined(separator: " ")
    }
    
    private var wordCount: Int {
        note.content.split { $0.isWhitespace || $0.isNewline }.count
    }
    
    private func highlightedText(_ text: String, highlight: String) -> Text {
        guard !highlight.isEmpty else { return Text(text) }
        
        let lowercasedText = text.lowercased()
        let lowercasedHighlight = highlight.lowercased()
        
        var result = Text("")
        var currentIndex = text.startIndex
        
        while let range = lowercasedText.range(of: lowercasedHighlight, range: currentIndex..<text.endIndex) {

            if currentIndex < range.lowerBound {
                result = result + Text(text[currentIndex..<range.lowerBound])
            }

            let matchText = String(text[range])
            result = result + Text(matchText).foregroundColor(.accentColor).bold()
            
            currentIndex = range.upperBound
        }
        
        if currentIndex < text.endIndex {
            result = result + Text(text[currentIndex...])
        }
        
        return result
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
