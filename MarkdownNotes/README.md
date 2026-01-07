# Markdown Notes App

A clean, simple markdown notes application for macOS built with SwiftUI.

- Creating, editing, and deleting projects and notes
- Nesting projects within other projects
- Markdown editing with basic preview (headers, lists, checkboxes, bold, italic, code)
- Context menus for quick actions
- Automatic note saving as you type
- **Keyboard shortcuts**: 
  - ⌘N - New note
  - ⌘⇧N - New project

## Tool Tips

- Right-click on projects to create subprojects, rename, or delete
- Right-click on notes to delete them
- Use the Preview/Edit toggle in the note editor to see your markdown rendered
- The character count shows at the bottom of the editor

## Architecture

The app uses:
- **SwiftUI** for the entire UI (macOS 14.0+)
- **ObservableObject** pattern for state management
- **NavigationSplitView** for the three-pane layout
- Simple data models (struct-based) that can easily be converted to Core Data entities

## TODO

1. Add Core Data - Replace the in-memory DataStore with Core Data for persistence
1a. Convert the `Project` and `Note` structs to Core Data entities
1b. Replace `DataStore` methods to work with NSManagedObjectContext
2. Enable iCloud sync - Use NSPersistentCloudKitContainer 
3. Enhanced markdown - Add support for images, code blocks, tables
4. Search - Add search across notes
5. Export - Export notes to PDF or other formats
6. Tabs - Implement the tab organization feature
7. Custom themes - Add theme/appearance options

