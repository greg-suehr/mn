import SwiftUI

@main
struct MarkdownNotesApp: App {
    @StateObject private var dataStore = DataStore()
    @StateObject private var shortcutsManager = KeyboardShortcutsManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(dataStore)
                .environmentObject(shortcutsManager)
                .frame(minWidth: 900, minHeight: 600)
        }
        .commands {
            // TODO: map new default hotkey for New Window (.newItem)
            CommandGroup(replacing: .newItem) {
                Button("New Note") {
                    if let project = dataStore.selectedProject {
                        dataStore.createNote(title: "Untitled Note", project: project)
                    }
                }
                .keyboardShortcut("n", modifiers: [.command, .option])
                .disabled(dataStore.selectedProject == nil)
                
                Button("New Project") {
                    dataStore.createProject(name: "New Project", parent: nil)
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])
                
                Divider()
            }
            
            CommandMenu("Format") {
                Section("Text Style") {
                    Button("Bold") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatBold)
                    }
                    .keyboardShortcut("b", modifiers: .command)
                    
                    Button("Italic") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatItalic)
                    }
                    .keyboardShortcut("i", modifiers: .command)
                    
                    Button("Underline") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatUnderline)
                    }
                    .keyboardShortcut("u", modifiers: .command)
                    
                    Button("Strikethrough") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatStrikethrough)
                    }
                    .keyboardShortcut("x", modifiers: [.command, .shift])
                }
                
                Divider()
                
                Section("Headings") {
                    Button("Heading 1") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatHeading1)
                    }
                    .keyboardShortcut("1", modifiers: .command)
                    
                    Button("Heading 2") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatHeading2)
                    }
                    .keyboardShortcut("2", modifiers: .command)
                    
                    Button("Heading 3") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatHeading3)
                    }
                    .keyboardShortcut("3", modifiers: .command)
                }
                
                Divider()
                
                Section("Code") {
                    Button("Inline Code") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatCode)
                    }
                    .keyboardShortcut("e", modifiers: .command)
                    
                    Button("Code Block") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatCodeBlock)
                    }
                    .keyboardShortcut("e", modifiers: [.command, .shift])
                }
                
                Divider()
                
                Section("Lists") {
                    Button("Bullet List") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatBulletList)
                    }
                    .keyboardShortcut("8", modifiers: [.command, .shift])
                    
                    Button("Numbered List") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatNumberedList)
                    }
                    .keyboardShortcut("7", modifiers: [.command, .shift])
                    
                    Button("Checkbox") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatCheckbox)
                    }
                    .keyboardShortcut("c", modifiers: [.command, .shift])
                }
                
                Divider()
                
                Section("Insert") {
                    Button("Link") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatLink)
                    }
                    .keyboardShortcut("k", modifiers: .command)
                    
                    Button("Quote") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatQuote)
                    }
                    .keyboardShortcut("'", modifiers: [.command, .shift])
                    
                    Button("Horizontal Rule") {
                        NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.formatHorizontalRule)
                    }
                    .keyboardShortcut("-", modifiers: [.command, .shift])
                }
            }
            
            CommandGroup(after: .toolbar) {
                Button("Toggle Preview") {
                    NotificationCenter.default.post(name: .formatAction, object: ShortcutAction.togglePreview)
                }
                .keyboardShortcut("p", modifiers: [.command, .shift])
            }
        }
        
        Settings {
            SettingsView()
                .environmentObject(shortcutsManager)
        }
    }
}

extension Notification.Name {
    static let formatAction = Notification.Name("formatAction")
}

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralSettingsView()
                .tabItem {
                    Label("General", systemImage: "gear")
                }
            
            KeyboardShortcutsSettingsView()
                .tabItem {
                    Label("Shortcuts", systemImage: "keyboard")
                }
            
            EditorSettingsView()
                .tabItem {
                    Label("Editor", systemImage: "pencil")
                }
        }
        .frame(width: 500, height: 400)
    }
}

struct GeneralSettingsView: View {
    @AppStorage("defaultProjectExpanded") var defaultProjectExpanded = true
    @AppStorage("showWordCount") var showWordCount = true
    @AppStorage("showCharacterCount") var showCharacterCount = true
    
    var body: some View {
        Form {
            Section("Projects") {
                Toggle("Expand projects by default", isOn: $defaultProjectExpanded)
            }
            
            Section("Editor") {
                Toggle("Show word count", isOn: $showWordCount)
                Toggle("Show character count", isOn: $showCharacterCount)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

struct KeyboardShortcutsSettingsView: View {
    @EnvironmentObject var shortcutsManager: KeyboardShortcutsManager
    @State private var selectedCategory: ShortcutCategory = .formatting
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Keyboard Shortcuts")
                .font(.headline)
            
            Text("Keyboard shortcut customization coming soon. Current shortcuts:")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Picker("Category", selection: $selectedCategory) {
                ForEach(ShortcutCategory.allCases, id: \.self) { category in
                    Text(category.rawValue).tag(category)
                }
            }
            .pickerStyle(.segmented)
            
            List {
                ForEach(ShortcutAction.allCases.filter { $0.category == selectedCategory }) { action in
                    HStack {
                        Text(action.displayName)
                        Spacer()
                        if let binding = shortcutsManager.binding(for: action) {
                            Text(binding.displayString)
                                .font(.system(.body, design: .monospaced))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(nsColor: .controlBackgroundColor))
                                .cornerRadius(4)
                        }
                    }
                }
            }
            
            HStack {
                Spacer()
                Button("Reset to Defaults") {
                    shortcutsManager.resetToDefaults()
                }
            }
        }
        .padding()
    }
}

struct EditorSettingsView: View {
    @AppStorage("editorFontSize") var editorFontSize = 14.0
    @AppStorage("editorLineSpacing") var editorLineSpacing = 1.2
    @AppStorage("useMonospacedFont") var useMonospacedFont = true
    
    var body: some View {
        Form {
            Section("Font") {
                Toggle("Use monospaced font", isOn: $useMonospacedFont)
                
                HStack {
                    Text("Font size")
                    Slider(value: $editorFontSize, in: 10...24, step: 1)
                    Text("\(Int(editorFontSize)) pt")
                        .frame(width: 40)
                }
            }
            
            Section("Spacing") {
                HStack {
                    Text("Line spacing")
                    Slider(value: $editorLineSpacing, in: 1.0...2.0, step: 0.1)
                    Text(String(format: "%.1f", editorLineSpacing))
                        .frame(width: 30)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
