import SwiftUI

struct ProjectSidebar: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var editingProject: Project?
    
    var body: some View {
        List(selection: $dataStore.selectedProject) {
            ForEach(dataStore.getRootProjects()) { project in
                ProjectRow(project: project, level: 0)
            }
        }
        .navigationTitle("Projects")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    dataStore.createProject(name: "New Project", parent: nil)
                }) {
                    Image(systemName: "plus")
                }
            }
        }
        .contextMenu(forSelectionType: Project.self) { projects in
            if let project = projects.first {
                Button("New Subproject") {
                    dataStore.createProject(name: "New Subproject", parent: project)
                }
                
                Button("Rename") {
                    editingProject = project
                }
                
                Divider()
                
                Button("Delete", role: .destructive) {
                    dataStore.deleteProject(project)
                }
            }
        }
        .sheet(item: $editingProject) { project in
            RenameProjectSheet(project: project)
        }
    }
}

struct ProjectRow: View {
    @EnvironmentObject var dataStore: DataStore
    let project: Project
    let level: Int
    @State private var isExpanded = true
    
    var body: some View {
        DisclosureGroup(
            isExpanded: $isExpanded,
            content: {
                ForEach(dataStore.getChildProjects(of: project)) { childProject in
                    ProjectRow(project: childProject, level: level + 1)
                }
            },
            label: {
                HStack {
                    Image(systemName: "folder.fill")
                        .foregroundColor(.blue)
                    Text(project.name)
                }
                .tag(project)
            }
        )
    }
}

struct RenameProjectSheet: View {
    @EnvironmentObject var dataStore: DataStore
    @Environment(\.dismiss) var dismiss
    let project: Project
    @State private var newName: String
    
    init(project: Project) {
        self.project = project
        _newName = State(initialValue: project.name)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Rename Project")
                .font(.headline)
            
            TextField("Project Name", text: $newName)
                .textFieldStyle(.roundedBorder)
            
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.escape)
                
                Button("Rename") {
                    var updatedProject = project
                    updatedProject.name = newName
                    dataStore.updateProject(updatedProject)
                    dismiss()
                }
                .keyboardShortcut(.return)
                .disabled(newName.isEmpty)
            }
        }
        .padding()
        .frame(width: 300)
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
