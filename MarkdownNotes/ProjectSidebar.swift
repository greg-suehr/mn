import SwiftUI

struct ProjectSidebar: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var editingProject: Project?
    @State private var isCreatingProject = false
    @State private var newProjectName = ""
    @State private var expandedProjects: Set<UUID> = []
    @AppStorage("defaultProjectExpanded") var defaultProjectExpanded = true
    
    var body: some View {
        List(selection: $dataStore.selectedProject) {
            Section {
                ForEach(dataStore.getRootProjects()) { project in
                    ProjectRow(
                        project: project,
                        level: 0,
                        expandedProjects: $expandedProjects,
                        onRename: { editingProject = $0 },
                        onCreateSubproject: { parent in
                            createSubproject(parent: parent)
                        }
                    )
                }
            } header: {
                HStack {
                    Text("Projects")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(dataStore.getRootProjects().count)")
                        .font(.caption)
                        //.foregroundColor(.tertiary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(nsColor: .controlBackgroundColor))
                        .cornerRadius(4)
                }
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Projects")
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button(action: { isCreatingProject = true }) {
                    Image(systemName: "plus")
                }
                .help("New Project (⇧⌘N)")
            }
        }
        .contextMenu(forSelectionType: Project.self) { projects in
            if let project = projects.first {
                Button {
                    createSubproject(parent: project)
                } label: {
                    Label("New Subproject", systemImage: "folder.badge.plus")
                }
                
                Button {
                    editingProject = project
                } label: {
                    Label("Rename", systemImage: "pencil")
                }
                
                Divider()
                
                Button {
                    duplicateProject(project)
                } label: {
                    Label("Duplicate", systemImage: "doc.on.doc")
                }
                
                Divider()
                
                Button(role: .destructive) {
                    dataStore.deleteProject(project)
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
        .sheet(item: $editingProject) { project in
            RenameProjectSheet(project: project)
        }
        .sheet(isPresented: $isCreatingProject) {
            NewProjectSheet(
                projectName: $newProjectName,
                onCreate: {
                    dataStore.createProject(name: newProjectName.isEmpty ? "New Project" : newProjectName, parent: nil)
                    newProjectName = ""
                }
            )
        }
        .onAppear {
            // Expand all projects by default if setting is enabled
            if defaultProjectExpanded {
                expandedProjects = Set(dataStore.projects.map { $0.id })
            }
        }
    }
    
    private func createSubproject(parent: Project) {
        let subproject = Project(name: "New Subproject", parentId: parent.id)
        dataStore.projects.append(subproject)
        expandedProjects.insert(parent.id)
        dataStore.selectedProject = subproject
    }
    
    private func duplicateProject(_ project: Project) {
        let newProject = Project(
            name: "\(project.name) (Copy)",
            parentId: project.parentId
        )
        dataStore.projects.append(newProject)
        
        // Duplicate notes
        let notesToCopy = dataStore.notes.filter { $0.projectId == project.id }
        for note in notesToCopy {
            let newNote = Note(
                title: note.title,
                content: note.content,
                projectId: newProject.id
            )
            dataStore.notes.append(newNote)
        }
        
        dataStore.selectedProject = newProject
    }
}

struct ProjectRow: View {
    @EnvironmentObject var dataStore: DataStore
    let project: Project
    let level: Int
    @Binding var expandedProjects: Set<UUID>
    var onRename: (Project) -> Void
    var onCreateSubproject: (Project) -> Void
    
    @State private var isHovering = false
    
    private var childProjects: [Project] {
        dataStore.getChildProjects(of: project)
    }
    
    private var hasChildren: Bool {
        !childProjects.isEmpty
    }
    
    private var isExpanded: Bool {
        expandedProjects.contains(project.id)
    }
    
    private var noteCount: Int {
        dataStore.notes.filter { $0.projectId == project.id }.count
    }
    
    var body: some View {
        Group {
            if hasChildren {
                DisclosureGroup(
                    isExpanded: Binding(
                        get: { isExpanded },
                        set: { newValue in
                            if newValue {
                                expandedProjects.insert(project.id)
                            } else {
                                expandedProjects.remove(project.id)
                            }
                        }
                    )
                ) {
                    ForEach(childProjects) { childProject in
                        ProjectRow(
                            project: childProject,
                            level: level + 1,
                            expandedProjects: $expandedProjects,
                            onRename: onRename,
                            onCreateSubproject: onCreateSubproject
                        )
                    }
                } label: {
                    projectLabel
                }
            } else {
                projectLabel
            }
        }
    }
    
    private var projectLabel: some View {
        HStack(spacing: 8) {
            Image(systemName: hasChildren ? "folder.fill" : "folder")
                .foregroundColor(folderColor)
                .font(.system(size: 14))
            
            Text(project.name)
                .lineLimit(1)
            
            Spacer()
            
            if noteCount > 0 {
                Text("\(noteCount)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(4)
            }
        }
        .tag(project)
        .onHover { hovering in
            isHovering = hovering
        }
    }
    
    private var folderColor: Color {
        if dataStore.selectedProject?.id == project.id {
            return .white
        }
        
        // Different colors based on nesting level for visual hierarchy
        switch level {
        case 0: return .blue
        case 1: return .cyan
        case 2: return .teal
        default: return .mint
        }
    }
}

struct RenameProjectSheet: View {
    @EnvironmentObject var dataStore: DataStore
    @Environment(\.dismiss) var dismiss
    let project: Project
    @State private var newName: String
    @FocusState private var isFocused: Bool
    
    init(project: Project) {
        self.project = project
        _newName = State(initialValue: project.name)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Image(systemName: "folder.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
                Text("Rename Project")
                    .font(.headline)
            }
            
            TextField("Project Name", text: $newName)
                .textFieldStyle(.roundedBorder)
                .focused($isFocused)
                .onSubmit {
                    rename()
                }
            
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.escape)
                
                Spacer()
                
                Button("Rename") {
                    rename()
                }
                .keyboardShortcut(.return)
                .disabled(newName.isEmpty)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 320)
        .onAppear {
            isFocused = true
        }
    }
    
    private func rename() {
        guard !newName.isEmpty else { return }
        var updatedProject = project
        updatedProject.name = newName
        dataStore.updateProject(updatedProject)
        dismiss()
    }
}

struct NewProjectSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var projectName: String
    var onCreate: () -> Void
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Image(systemName: "folder.badge.plus")
                    .foregroundColor(.blue)
                    .font(.title2)
                Text("New Project")
                    .font(.headline)
            }
            
            TextField("Project Name", text: $projectName)
                .textFieldStyle(.roundedBorder)
                .focused($isFocused)
                .onSubmit {
                    create()
                }
            
            HStack {
                Button("Cancel") {
                    projectName = ""
                    dismiss()
                }
                .keyboardShortcut(.escape)
                
                Spacer()
                
                Button("Create") {
                    create()
                }
                .keyboardShortcut(.return)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 320)
        .onAppear {
            isFocused = true
        }
    }
    
    private func create() {
        onCreate()
        dismiss()
    }
}

#Preview {
    NavigationSplitView {
        ProjectSidebar()
            .environmentObject(DataStore())
    } detail: {
        Text("Select a project")
    }
}
