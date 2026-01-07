import SwiftUI

struct NoteEditor: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var editingTitle: String = ""
    @State private var editingContent: String = ""
    @State private var showingPreview = false
    
    var body: some View {
        Group {
            if let note = dataStore.selectedNote {
                VStack(spacing: 0) {
                    TextField("Title", text: $editingTitle, axis: .vertical)
                        .font(.title)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(Color(nsColor: .textBackgroundColor))
                        .onChange(of: editingTitle) { oldValue, newValue in
                            updateNote(title: newValue, content: editingContent)
                        }
                        .onAppear {
                            editingTitle = note.title
                            editingContent = note.content
                        }
                        .onChange(of: note) { oldValue, newValue in
                            editingTitle = newValue.title
                            editingContent = newValue.content
                        }
                    
                    Divider()
                    
                    HStack {
                        Button(action: { showingPreview.toggle() }) {
                            Label(showingPreview ? "Edit" : "Preview", systemImage: showingPreview ? "pencil" : "eye")
                        }
                        
                        Spacer()
                        
                        Text("\(editingContent.count) characters")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color(nsColor: .controlBackgroundColor))
                    
                    Divider()
                    
                    if showingPreview {
                        ScrollView {
                            MarkdownPreview(markdown: editingContent)
                                .padding()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        TextEditor(text: $editingContent)
                            .font(.body)
                            .padding(8)
                            .onChange(of: editingContent) { oldValue, newValue in
                                updateNote(title: editingTitle, content: newValue)
                            }
                    }
                }
            } else {
                ContentUnavailableView(
                    "No Note Selected",
                    systemImage: "doc.text",
                    description: Text("Select or create a note to start editing")
                )
            }
        }
    }
    
    private func updateNote(title: String, content: String) {
        guard var note = dataStore.selectedNote else { return }
        note.title = title
        note.content = content
        dataStore.updateNote(note)
    }
}

struct MarkdownPreview: View {
    let markdown: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(parseMarkdown(markdown), id: \.self) { element in
                renderElement(element)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func parseMarkdown(_ text: String) -> [MarkdownElement] {
        var elements: [MarkdownElement] = []
        let lines = text.components(separatedBy: .newlines)
        
        for line in lines {
            if line.hasPrefix("# ") {
                elements.append(.heading1(String(line.dropFirst(2))))
            } else if line.hasPrefix("## ") {
                elements.append(.heading2(String(line.dropFirst(3))))
            } else if line.hasPrefix("### ") {
                elements.append(.heading3(String(line.dropFirst(4))))
            } else if line.hasPrefix("- [ ]") {
                elements.append(.checkbox(String(line.dropFirst(6)), false))
            } else if line.hasPrefix("- [x]") {
                elements.append(.checkbox(String(line.dropFirst(6)), true))
            } else if line.hasPrefix("- ") || line.hasPrefix("* ") {
                elements.append(.bullet(String(line.dropFirst(2))))
            } else if line.range(of: #"^\d+\."#, options: .regularExpression) != nil {
                let content = line.replacingOccurrences(of: #"^\d+\.\s*"#, with: "", options: .regularExpression)
                elements.append(.numbered(content))
            } else if !line.isEmpty {
                elements.append(.paragraph(line))
            }
        }
        
        return elements
    }
    
    @ViewBuilder
    private func renderElement(_ element: MarkdownElement) -> some View {
        switch element {
        case .heading1(let text):
            Text(text)
                .font(.system(size: 28, weight: .bold))
                .padding(.top, 8)
        case .heading2(let text):
            Text(text)
                .font(.system(size: 22, weight: .semibold))
                .padding(.top, 6)
        case .heading3(let text):
            Text(text)
                .font(.system(size: 18, weight: .semibold))
                .padding(.top, 4)
        case .paragraph(let text):
            Text(processInlineMarkdown(text))
                .font(.body)
        case .bullet(let text):
            HStack(alignment: .top, spacing: 8) {
                Text("•")
                Text(processInlineMarkdown(text))
            }
        case .numbered(let text):
            HStack(alignment: .top, spacing: 8) {
                Text("1.")
                Text(processInlineMarkdown(text))
            }
        case .checkbox(let text, let checked):
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: checked ? "checkmark.square.fill" : "square")
                    .foregroundColor(checked ? .blue : .secondary)
                Text(text)
                    .strikethrough(checked)
                    .foregroundColor(checked ? .secondary : .primary)
            }
        }
    }
    
    private func processInlineMarkdown(_ text: String) -> AttributedString {
        var attributedString = AttributedString(text)
        
        let boldPattern = #"\*\*(.+?)\*\*|__(.+?)__"#
        if let regex = try? NSRegularExpression(pattern: boldPattern) {
            let nsString = text as NSString
            let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsString.length))
            for match in matches.reversed() {
                let range = match.range(at: 1).location != NSNotFound ? match.range(at: 1) : match.range(at: 2)
                if let swiftRange = Range(range, in: text) {
                    if let attrRange = Range(swiftRange, in: attributedString) {
                        attributedString[attrRange].font = .body.bold()
                    }
                }
            }
        }
        
        let italicPattern = #"\*(.+?)\*|_(.+?)_"#
        if let regex = try? NSRegularExpression(pattern: italicPattern) {
            let nsString = text as NSString
            let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsString.length))
            for match in matches.reversed() {
                let range = match.range(at: 1).location != NSNotFound ? match.range(at: 1) : match.range(at: 2)
                if let swiftRange = Range(range, in: text) {
                    if let attrRange = Range(swiftRange, in: attributedString) {
                        attributedString[attrRange].font = .body.italic()
                    }
                }
            }
        }
        
        let codePattern = #"`(.+?)`"#
        if let regex = try? NSRegularExpression(pattern: codePattern) {
            let nsString = text as NSString
            let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsString.length))
            for match in matches.reversed() {
                if let swiftRange = Range(match.range(at: 1), in: text) {
                    if let attrRange = Range(swiftRange, in: attributedString) {
                        attributedString[attrRange].font = .monospaced(.body)()
                        attributedString[attrRange].backgroundColor = Color(nsColor: .controlBackgroundColor)
                    }
                }
            }
        }
        
        return attributedString
    }
}

enum MarkdownElement: Hashable {
    case heading1(String)
    case heading2(String)
    case heading3(String)
    case paragraph(String)
    case bullet(String)
    case numbered(String)
    case checkbox(String, Bool)
}

#Preview {
    NoteEditor()
        .environmentObject(DataStore())
        .frame(width: 600, height: 800)
}
