import SwiftUI
import MarkdownUI
import UniformTypeIdentifiers

struct EditorView: View {
    @ObservedObject var note: Note
    @State private var editableTitle: String = ""
    @State private var editableContent: String = ""
    @State private var isPreviewMode = false
    @State private var fontSize: CGFloat = 14
    @State private var lineSpacing: CGFloat = 4
    @EnvironmentObject var appData: AppData
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        VStack(spacing: 0) {
            // Title bar - only show in edit mode
            if !isPreviewMode {
                HStack {
                    TextField("Title", text: $editableTitle)
                        .textFieldStyle(.plain)
                        .font(.title2)
                        .foregroundColor(themeManager.colors.text)
                        .onChange(of: editableTitle) { newValue in
                            note.title = newValue
                            note.updateModifiedDate()
                        }
                    
                    Spacer()
                    
                    // Preview toggle for markdown
                    if note.fileType == .markdown {
                        Button(action: { isPreviewMode.toggle() }) {
                            Label(isPreviewMode ? "Edit" : "Preview", 
                                  systemImage: isPreviewMode ? "pencil" : "eye")
                        }
                        .buttonStyle(.bordered)
                    }
                    
                    Text(note.fileType.rawValue.uppercased())
                        .font(.caption)
                        .foregroundColor(themeManager.colors.secondaryText)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(themeManager.colors.accentBackground)
                        .cornerRadius(4)
                }
                .padding()
                .background(themeManager.colors.secondaryBackground)
                
                Divider()
                    .background(themeManager.colors.divider)
            }
            
            // Content area
            if isPreviewMode && note.fileType == .markdown {
                ZStack(alignment: .topTrailing) {
                    MarkdownPreview(content: editableContent)
                    
                    // Floating edit button
                    Button(action: { isPreviewMode.toggle() }) {
                        Label("Edit", systemImage: "pencil")
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.bordered)
                    .background(.ultraThinMaterial)
                    .cornerRadius(8)
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    .padding(16)
                }
            } else {
                VStack(spacing: 0) {
                    // Editor toolbar
                    HStack(spacing: 12) {
                        // Font size controls
                        HStack(spacing: 4) {
                            Button(action: { if fontSize > 8 { fontSize -= 1 } }) {
                                Image(systemName: "textformat.size.smaller")
                                    .foregroundColor(themeManager.colors.text)
                            }
                            .buttonStyle(.plain)
                            .disabled(fontSize <= 8)
                            
                            Text("\(Int(fontSize))")
                                .font(.caption)
                                .foregroundColor(themeManager.colors.secondaryText)
                                .frame(width: 24)
                            
                            Button(action: { if fontSize < 48 { fontSize += 1 } }) {
                                Image(systemName: "textformat.size.larger")
                                    .foregroundColor(themeManager.colors.text)
                            }
                            .buttonStyle(.plain)
                            .disabled(fontSize >= 48)
                        }
                        .help("Font size")
                        
                        Divider()
                            .frame(height: 16)
                        
                        // Line spacing controls
                        HStack(spacing: 4) {
                            Button(action: { if lineSpacing > 0 { lineSpacing -= 1 } }) {
                                Image(systemName: "arrow.down.to.line")
                                    .foregroundColor(themeManager.colors.text)
                            }
                            .buttonStyle(.plain)
                            .disabled(lineSpacing <= 0)
                            
                            Text("\(Int(lineSpacing))")
                                .font(.caption)
                                .foregroundColor(themeManager.colors.secondaryText)
                                .frame(width: 24)
                            
                            Button(action: { if lineSpacing < 20 { lineSpacing += 1 } }) {
                                Image(systemName: "arrow.up.to.line")
                                    .foregroundColor(themeManager.colors.text)
                            }
                            .buttonStyle(.plain)
                            .disabled(lineSpacing >= 20)
                        }
                        .help("Line spacing")
                        
                        Spacer()
                        
                        // Word and character count
                        HStack(spacing: 12) {
                            Text("\(wordCount) words")
                                .font(.caption)
                                .foregroundColor(themeManager.colors.secondaryText)
                            Text("\(characterCount) chars")
                                .font(.caption)
                                .foregroundColor(themeManager.colors.secondaryText)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(themeManager.colors.secondaryBackground)
                    
                    Divider()
                        .background(themeManager.colors.divider)
                    
                    // Text editor
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $editableContent)
                            .font(.system(size: fontSize, design: .monospaced))
                            .lineSpacing(lineSpacing)
                            .foregroundColor(themeManager.colors.text)
                            .tint(themeManager.colors.accent)
                            .padding()
                            .scrollContentBackground(.hidden)
                            .background(themeManager.colors.background)
                            .onChange(of: editableContent) { newValue in
                                note.content = newValue
                                note.updateModifiedDate()
                            }
                    }
                }
            }
        }
        .background(themeManager.colors.background)
        .toolbar {
            ToolbarItemGroup {
                Menu {
                    Button("Plain Text (.txt)") {
                        note.fileType = .text
                        isPreviewMode = false
                    }
                    Button("Markdown (.md)") {
                        note.fileType = .markdown
                    }
                } label: {
                    Image(systemName: "doc.badge.gearshape")
                        .foregroundColor(.white)
                }
                .help("Change file type")
                
                Button(action: saveToFile) {
                    Image(systemName: "square.and.arrow.down")
                        .foregroundColor(.white)
                }
                .help("Export note")
                
                Button(action: openFile) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(.white)
                }
                .help("Import file")
            }
        }
        .onAppear {
            // Initialize state when view appears
            editableTitle = note.title
            editableContent = note.content
            isPreviewMode = false
        }
        .id(note.id) // Force view recreation when note changes
    }
    
    private var wordCount: Int {
        let words = editableContent.components(separatedBy: .whitespacesAndNewlines)
        return words.filter { !$0.isEmpty }.count
    }
    
    private var characterCount: Int {
        return editableContent.count
    }
    
    private func saveToFile() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = note.title
        let markdownType = UTType(filenameExtension: "md") ?? .data
        panel.allowedContentTypes = [note.fileType == .text ? .plainText : markdownType]
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                try? note.content.write(to: url, atomically: true, encoding: .utf8)
            }
        }
    }
    
    private func openFile() {
        let panel = NSOpenPanel()
        let markdownType = UTType(filenameExtension: "md") ?? .data
        panel.allowedContentTypes = [.plainText, markdownType]
        panel.allowsMultipleSelection = false
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                if let content = try? String(contentsOf: url, encoding: .utf8) {
                    note.title = url.deletingPathExtension().lastPathComponent
                    note.content = content
                    editableTitle = note.title
                    editableContent = note.content
                    
                    if url.pathExtension == "md" {
                        note.fileType = .markdown
                    } else {
                        note.fileType = .text
                    }
                    
                    note.updateModifiedDate()
                }
            }
        }
    }
}

struct MarkdownPreview: View {
    let content: String
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        ScrollView {
            Markdown(content)
                .markdownTheme(customTheme)
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(themeManager.colors.background)
    }
    
    private var customTheme: Theme {
        let colors = themeManager.colors
        
        return Theme()
            .text {
                ForegroundColor(colors.text)
                FontSize(16)
                BackgroundColor(colors.background)
            }
            .strong {
                ForegroundColor(colors.text)
                FontWeight(.semibold)
            }
            .emphasis {
                ForegroundColor(colors.text)
            }
            .link {
                ForegroundColor(colors.accent)
            }
            .heading1 { configuration in
                VStack(alignment: .leading, spacing: 8) {
                    configuration.label
                        .foregroundStyle(colors.text)
                        .fontWeight(.bold)
                        .markdownMargin(top: .rem(1.5), bottom: .rem(1))
                        .markdownTextStyle {
                            FontSize(.rem(2))
                        }
                    Rectangle()
                        .fill(colors.divider)
                        .frame(height: 1)
                }
            }
            .heading2 { configuration in
                VStack(alignment: .leading, spacing: 8) {
                    configuration.label
                        .foregroundStyle(colors.text)
                        .fontWeight(.bold)
                        .markdownMargin(top: .rem(1.5), bottom: .rem(1))
                        .markdownTextStyle {
                            FontSize(.rem(1.5))
                        }
                    Rectangle()
                        .fill(colors.divider)
                        .frame(height: 1)
                }
            }
            .heading3 { configuration in
                configuration.label
                    .foregroundStyle(colors.text)
                    .fontWeight(.semibold)
                    .markdownMargin(top: .rem(1.5), bottom: .rem(1))
                    .markdownTextStyle {
                        FontSize(.rem(1.25))
                    }
            }
            .heading4 { configuration in
                configuration.label
                    .foregroundStyle(colors.text)
                    .fontWeight(.semibold)
                    .markdownMargin(top: .rem(1), bottom: .rem(0.6))
            }
            .heading5 { configuration in
                configuration.label
                    .foregroundStyle(colors.text)
                    .fontWeight(.semibold)
                    .markdownMargin(top: .rem(1), bottom: .rem(0.6))
                    .markdownTextStyle {
                        FontSize(.rem(0.875))
                    }
            }
            .heading6 { configuration in
                configuration.label
                    .foregroundStyle(colors.secondaryText)
                    .fontWeight(.semibold)
                    .markdownMargin(top: .rem(1), bottom: .rem(0.6))
                    .markdownTextStyle {
                        FontSize(.rem(0.85))
                    }
            }
            .paragraph { configuration in
                configuration.label
                    .foregroundStyle(colors.text)
                    .markdownMargin(top: .zero, bottom: .rem(1))
            }
            .blockquote { configuration in
                HStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(colors.accent)
                        .frame(width: 4)
                    configuration.label
                        .foregroundStyle(colors.secondaryText)
                        .markdownTextStyle {
                            BackgroundColor(colors.secondaryBackground.opacity(0.5))
                        }
                        .relativePadding(.horizontal, length: .em(1))
                        .relativePadding(.vertical, length: .em(0.5))
                }
                .markdownMargin(top: .zero, bottom: .rem(1))
            }
            .codeBlock { configuration in
                configuration.label
                    .foregroundStyle(colors.text)
                    .markdownTextStyle {
                        FontFamilyVariant(.monospaced)
                        FontSize(.em(0.85))
                        BackgroundColor(colors.secondaryBackground)
                    }
                    .padding(16)
                    .background(colors.secondaryBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(colors.divider, lineWidth: 1)
                    )
                    .markdownMargin(top: .zero, bottom: .rem(1))
            }
            .code {
                ForegroundColor(colors.text)
                BackgroundColor(colors.secondaryBackground.opacity(0.8))
                FontFamilyVariant(.monospaced)
                FontSize(.em(0.85))
            }
            .listItem { configuration in
                configuration.label
                    .foregroundStyle(colors.text)
                    .markdownMargin(top: .em(0.25), bottom: .em(0.25))
            }
            .table { configuration in
                configuration.label
                    .foregroundStyle(colors.text)
                    .markdownMargin(top: .zero, bottom: .rem(1))
            }
            .thematicBreak {
                Divider()
                    .background(colors.divider)
                    .markdownMargin(top: .rem(1.5), bottom: .rem(1.5))
            }
    }
}
