import SwiftUI
import AppKit

enum ShortcutAction: String, CaseIterable, Identifiable, Codable {
    case newNote = "newNote"
    case newProject = "newProject"
    case deleteNote = "deleteNote"
    case togglePreview = "togglePreview"
    case focusSearch = "focusSearch"
    
    case formatBold = "formatBold"
    case formatItalic = "formatItalic"
    case formatUnderline = "formatUnderline"
    case formatStrikethrough = "formatStrikethrough"
    case formatCode = "formatCode"
    case formatCodeBlock = "formatCodeBlock"
    case formatHeading1 = "formatHeading1"
    case formatHeading2 = "formatHeading2"
    case formatHeading3 = "formatHeading3"
    case formatBulletList = "formatBulletList"
    case formatNumberedList = "formatNumberedList"
    case formatCheckbox = "formatCheckbox"
    case formatLink = "formatLink"
    case formatQuote = "formatQuote"
    case formatHorizontalRule = "formatHorizontalRule"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .newNote: return "New Note"
        case .newProject: return "New Project"
        case .deleteNote: return "Delete Note"
        case .togglePreview: return "Toggle Preview"
        case .focusSearch: return "Search"
        case .formatBold: return "Bold"
        case .formatItalic: return "Italic"
        case .formatUnderline: return "Underline"
        case .formatStrikethrough: return "Strikethrough"
        case .formatCode: return "Inline Code"
        case .formatCodeBlock: return "Code Block"
        case .formatHeading1: return "Heading 1"
        case .formatHeading2: return "Heading 2"
        case .formatHeading3: return "Heading 3"
        case .formatBulletList: return "Bullet List"
        case .formatNumberedList: return "Numbered List"
        case .formatCheckbox: return "Checkbox"
        case .formatLink: return "Link"
        case .formatQuote: return "Quote"
        case .formatHorizontalRule: return "Horizontal Rule"
        }
    }
    
    var category: ShortcutCategory {
        switch self {
        case .newNote, .newProject, .deleteNote, .togglePreview, .focusSearch:
            return .navigation
        default:
            return .formatting
        }
    }
}

enum ShortcutCategory: String, CaseIterable {
    case navigation = "Navigation"
    case formatting = "Formatting"
}

struct ShortcutBinding: Codable, Equatable {
    var key: String
    var modifiers: ModifierSet
    
    struct ModifierSet: OptionSet, Codable, Equatable {
        let rawValue: Int
        
        static let command = ModifierSet(rawValue: 1 << 0)
        static let shift = ModifierSet(rawValue: 1 << 1)
        static let option = ModifierSet(rawValue: 1 << 2)
        static let control = ModifierSet(rawValue: 1 << 3)
        
        var eventModifiers: EventModifiers {
            var result: EventModifiers = []
            if contains(.command) { result.insert(.command) }
            if contains(.shift) { result.insert(.shift) }
            if contains(.option) { result.insert(.option) }
            if contains(.control) { result.insert(.control) }
            return result
        }
        
        var displayString: String {
            var parts: [String] = []
            if contains(.control) { parts.append("⌃") }
            if contains(.option) { parts.append("⌥") }
            if contains(.shift) { parts.append("⇧") }
            if contains(.command) { parts.append("⌘") }
            return parts.joined()
        }
    }
    
    var displayString: String {
        "\(modifiers.displayString)\(key.uppercased())"
    }
    
    init(key: String, modifiers: ModifierSet) {
        self.key = key.lowercased()
        self.modifiers = modifiers
    }
    
    // Convenience initializers
    static func cmd(_ key: String) -> ShortcutBinding {
        ShortcutBinding(key: key, modifiers: .command)
    }
    
    static func cmdShift(_ key: String) -> ShortcutBinding {
        ShortcutBinding(key: key, modifiers: [.command, .shift])
    }
    
    static func cmdOption(_ key: String) -> ShortcutBinding {
        ShortcutBinding(key: key, modifiers: [.command, .option])
    }
}

class KeyboardShortcutsManager: ObservableObject {
    static let shared = KeyboardShortcutsManager()
    
    @Published var bindings: [ShortcutAction: ShortcutBinding]
    
    private let userDefaultsKey = "userKeyboardShortcuts"
    
    init() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let saved = try? JSONDecoder().decode([ShortcutAction: ShortcutBinding].self, from: data) {
            self.bindings = saved
        } else {
            self.bindings = Self.defaultBindings
        }
    }
    
    static let defaultBindings: [ShortcutAction: ShortcutBinding] = [
        .newNote: .cmdOption("n"),
        .newProject: .cmdShift("n"),
        .deleteNote: .cmd("backspace"),
        .togglePreview: .cmdShift("p"),
        .focusSearch: .cmd("f"),
        
        .formatBold: .cmd("b"),
        .formatItalic: .cmd("i"),
        .formatUnderline: .cmd("u"),
        .formatStrikethrough: .cmdShift("x"),
        .formatCode: .cmd("e"),
        .formatCodeBlock: .cmdShift("e"),
        .formatHeading1: .cmd("1"),
        .formatHeading2: .cmd("2"),
        .formatHeading3: .cmd("3"),
        .formatBulletList: .cmdShift("8"),
        .formatNumberedList: .cmdShift("7"),
        .formatCheckbox: .cmdShift("c"),
        .formatLink: .cmd("k"),
        .formatQuote: .cmdShift("'"),
        .formatHorizontalRule: .cmdShift("-"),
    ]
    
    func binding(for action: ShortcutAction) -> ShortcutBinding? {
        bindings[action]
    }
    
    func updateBinding(_ binding: ShortcutBinding, for action: ShortcutAction) {
        bindings[action] = binding
        saveBindings()
    }
    
    func resetToDefaults() {
        bindings = Self.defaultBindings
        saveBindings()
    }
    
    private func saveBindings() {
        if let data = try? JSONEncoder().encode(bindings) {
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        }
    }
}

struct MarkdownFormatter {
    enum FormatType {
        case wrap(String, String)
        case prefix(String)
        case block(String)
        case toggle(String, String)
    }
    
    static func format(_ action: ShortcutAction, text: String, selectedRange: NSRange) -> (newText: String, newSelection: NSRange) {
        let nsText = text as NSString
        
        switch action {
        case .formatBold:
            return wrapSelection(text: text, range: selectedRange, prefix: "**", suffix: "**")
        case .formatItalic:
            return wrapSelection(text: text, range: selectedRange, prefix: "*", suffix: "*")
        case .formatUnderline:
            return wrapSelection(text: text, range: selectedRange, prefix: "<u>", suffix: "</u>")
        case .formatStrikethrough:
            return wrapSelection(text: text, range: selectedRange, prefix: "~~", suffix: "~~")
        case .formatCode:
            return wrapSelection(text: text, range: selectedRange, prefix: "`", suffix: "`")
        case .formatCodeBlock:
            return wrapSelection(text: text, range: selectedRange, prefix: "```\n", suffix: "\n```")
        case .formatHeading1:
            return toggleLinePrefix(text: text, range: selectedRange, prefix: "# ")
        case .formatHeading2:
            return toggleLinePrefix(text: text, range: selectedRange, prefix: "## ")
        case .formatHeading3:
            return toggleLinePrefix(text: text, range: selectedRange, prefix: "### ")
        case .formatBulletList:
            return toggleLinePrefix(text: text, range: selectedRange, prefix: "- ")
        case .formatNumberedList:
            return toggleLinePrefix(text: text, range: selectedRange, prefix: "1. ")
        case .formatCheckbox:
            return toggleLinePrefix(text: text, range: selectedRange, prefix: "- [ ] ")
        case .formatLink:
            return insertLink(text: text, range: selectedRange)
        case .formatQuote:
            return toggleLinePrefix(text: text, range: selectedRange, prefix: "> ")
        case .formatHorizontalRule:
            return insertAtCursor(text: text, range: selectedRange, insertion: "\n---\n")
        default:
            return (text, selectedRange)
        }
    } 
    
    private static func wrapSelection(text: String, range: NSRange, prefix: String, suffix: String) -> (String, NSRange) {
        let nsText = text as NSString
        let selectedText = range.length > 0 ? nsText.substring(with: range) : "text"
        
        let prefixLen = prefix.count
        let suffixLen = suffix.count
        
        if range.length > 0 {
            let expandedStart = max(0, range.location - prefixLen)
            let expandedEnd = min(text.count, range.location + range.length + suffixLen)
            let expandedRange = NSRange(location: expandedStart, length: expandedEnd - expandedStart)
            let expandedText = nsText.substring(with: expandedRange)
            
            if expandedText.hasPrefix(prefix) && expandedText.hasSuffix(suffix) {
                let newText = nsText.replacingCharacters(in: expandedRange, with: selectedText)
                let newRange = NSRange(location: expandedStart, length: selectedText.count)
                return (newText, newRange)
            }
        }
        
        let replacement = "\(prefix)\(selectedText)\(suffix)"
        let newText = nsText.replacingCharacters(in: range, with: replacement)
        let newRange: NSRange
        if range.length > 0 {
            newRange = NSRange(location: range.location, length: replacement.count)
        } else {
            newRange = NSRange(location: range.location + prefixLen, length: selectedText.count)
        }
        return (newText, newRange)
    }
    
    private static func toggleLinePrefix(text: String, range: NSRange, prefix: String) -> (String, NSRange) {
        let nsText = text as NSString
        
        var lineStart = range.location
        while lineStart > 0 && nsText.character(at: lineStart - 1) != Character("\n").asciiValue! {
            lineStart -= 1
        }
        
        var lineEnd = range.location + range.length
        while lineEnd < text.count && nsText.character(at: lineEnd) != Character("\n").asciiValue! {
            lineEnd += 1
        }
        
        let lineRange = NSRange(location: lineStart, length: lineEnd - lineStart)
        let lineText = nsText.substring(with: lineRange)
        
        let headingPrefixes = ["# ", "## ", "### ", "#### "]
        let listPrefixes = ["- ", "* ", "1. ", "- [ ] ", "- [x] ", "> "]
        
        var newLineText: String
        var adjustment: Int
        
        if lineText.hasPrefix(prefix) {
            newLineText = String(lineText.dropFirst(prefix.count))
            adjustment = -prefix.count
        } else if headingPrefixes.contains(prefix), let existing = headingPrefixes.first(where: { lineText.hasPrefix($0) }) {
            newLineText = prefix + lineText.dropFirst(existing.count)
            adjustment = prefix.count - existing.count
        } else if listPrefixes.contains(prefix), let existing = listPrefixes.first(where: { lineText.hasPrefix($0) }) {
            newLineText = prefix + lineText.dropFirst(existing.count)
            adjustment = prefix.count - existing.count
        } else {
            newLineText = prefix + lineText
            adjustment = prefix.count
        }
        
        let newText = nsText.replacingCharacters(in: lineRange, with: newLineText)
        let newRange = NSRange(location: max(lineStart, range.location + adjustment), length: 0)
        return (newText, newRange)
    }
    
    private static func insertLink(text: String, range: NSRange) -> (String, NSRange) {
        let nsText = text as NSString
        let selectedText = range.length > 0 ? nsText.substring(with: range) : "link text"
        let replacement = "[\(selectedText)](url)"
        let newText = nsText.replacingCharacters(in: range, with: replacement)

        let urlStart = range.location + selectedText.count + 3
        let newRange = NSRange(location: urlStart, length: 3)
        return (newText, newRange)
    }
    
    private static func insertAtCursor(text: String, range: NSRange, insertion: String) -> (String, NSRange) {
        let nsText = text as NSString
        let newText = nsText.replacingCharacters(in: range, with: insertion)
        let newRange = NSRange(location: range.location + insertion.count, length: 0)
        return (newText, newRange)
    }
}

struct KeyEventHandlingView: NSViewRepresentable {
    var onKeyDown: (NSEvent) -> Bool
    
    func makeNSView(context: Context) -> KeyEventView {
        let view = KeyEventView()
        view.onKeyDown = onKeyDown
        return view
    }
    
    func updateNSView(_ nsView: KeyEventView, context: Context) {
        nsView.onKeyDown = onKeyDown
    }
    
    class KeyEventView: NSView {
        var onKeyDown: ((NSEvent) -> Bool)?
        
        override var acceptsFirstResponder: Bool { true }
        
        override func keyDown(with event: NSEvent) {
            if let handler = onKeyDown, handler(event) {
                return
            }
            super.keyDown(with: event)
        }
    }
}
