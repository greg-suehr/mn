import SwiftUI

class DataStore: ObservableObject {
    @Published var projects: [Project] = []
    @Published var notes: [Note] = []
    @Published var selectedProject: Project?
    @Published var selectedNote: Note?
    
    init() {
        loadMockData()
    }
    
    private func loadMockData() {
        let personalProject = Project(name: "Personal")
        let workProject = Project(name: "Work")
        let workSubProject1 = Project(name: "Current Sprint", parentId: workProject.id)
        let workSubProject2 = Project(name: "Ideas", parentId: workProject.id)
        let hobbyProject = Project(name: "Hobbies")
        
        projects = [personalProject, workProject, workSubProject1, workSubProject2, hobbyProject]
        
        notes = [
            Note(title: "Daily Journal", content: "# Daily Journal\n\nToday was a productive day!", projectId: personalProject.id),
            Note(title: "Grocery List", content: "# Grocery List\n\n- [ ] Milk\n- [ ] Eggs\n- [ ] Bread\n- [x] Coffee\n- [ ] Apples", projectId: personalProject.id),
            Note(title: "Meeting Notes", content: "# Team Standup - Jan 6\n\n## Attendees\n- Alice\n- Bob\n- Charlie\n\n## Discussion\n- Reviewed sprint progress\n- Discussed blockers\n- Planned next week", projectId: workProject.id),
            Note(title: "Feature Spec", content: "# New Feature Specification\n\n## Overview\nThis feature will allow users to...\n\n## Requirements\n1. User authentication\n2. Data persistence\n3. Real-time sync\n\n## Technical Approach\nWe'll use SwiftUI for the UI and Core Data for storage.", projectId: workSubProject1.id),
            Note(title: "Bug Report", content: "# Bug: App crashes on launch\n\n## Steps to reproduce\n1. Open app\n2. Select project\n3. Crash occurs\n\n## Expected behavior\nApp should open normally\n\n## Actual behavior\nApp crashes with error code 500", projectId: workSubProject1.id),
            Note(title: "Guitar Practice", content: "# Guitar Practice Log\n\n## January Goals\n- Master C major scale\n- Learn 3 new songs\n- Practice 30 min daily\n\n## Progress\nWeek 1: Consistent practice, feeling good about scales", projectId: hobbyProject.id),
        ]
        
        selectedProject = personalProject
    }
    
    func createProject(name: String, parent: Project?) {
        let project = Project(name: name, parentId: parent?.id)
        projects.append(project)
    }
    
    func deleteProject(_ project: Project) {
        notes.removeAll { $0.projectId == project.id }

        let childProjects = projects.filter { $0.parentId == project.id }
        for child in childProjects {
            deleteProject(child)
        }
        
        projects.removeAll { $0.id == project.id }
        
        if selectedProject?.id == project.id {
            selectedProject = projects.first
        }
    }
    
    func updateProject(_ project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index] = project
        }
    }
    
    func getChildProjects(of parent: Project?) -> [Project] {
        return projects.filter { $0.parentId == parent?.id }.sorted { $0.name < $1.name }
    }
    
    func getRootProjects() -> [Project] {
        return projects.filter { $0.parentId == nil }.sorted { $0.name < $1.name }
    }
    
    func createNote(title: String, project: Project) {
        let note = Note(title: title, projectId: project.id)
        notes.append(note)
        selectedNote = note
    }
    
    func deleteNote(_ note: Note) {
        notes.removeAll { $0.id == note.id }
        if selectedNote?.id == note.id {
            selectedNote = getNotesForProject(selectedProject)?.first
        }
    }
    
    func updateNote(_ note: Note) {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            var updatedNote = note
            updatedNote.modifiedAt = Date()
            notes[index] = updatedNote
        }
    }
    
    func getNotesForProject(_ project: Project?) -> [Note]? {
        guard let project = project else { return nil }
        return notes.filter { $0.projectId == project.id }.sorted { $0.modifiedAt > $1.modifiedAt }
    }
}
