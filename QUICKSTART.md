# PxNotes - Quick Start Guide

## Getting Started

### Opening the Project
```bash
open PxNotes.xcodeproj
```

### Building and Running
1. Press `⌘ + R` in Xcode to build and run
2. The app will launch with 3 sample folders: Notes, Personal, and Work

## Features Overview

### 📝 Creating and Editing Notes
- **New Note**: Click the pencil icon (📝) or press `⌘ + N`
- **Edit Title**: Click on the title field at the top of the editor
- **Edit Content**: Type in the main text area
- **Auto-Save**: Changes are saved automatically as you type

### 📁 Managing Folders
- **New Folder**: Click the folder+ icon (📁+) or press `⌘ + Shift + N`
- **Organize**: Drag notes between folders to organize them

### 🎯 Drag and Drop
1. Click and hold on any note in the sidebar
2. Drag it over a folder section header
3. Release to move the note to that folder

### 📄 File Types
- **Plain Text (.txt)**: Simple text files
- **Markdown (.md)**: Markdown formatted files
- Switch between types using the document icon menu in the toolbar

### 💾 Import/Export
- **Export**: Click the download icon (⬇️) to save a note as a file
- **Import**: Click the upload icon (⬆️) to open an existing .txt or .md file

### 🗑️ Deleting Notes
- Right-click on any note
- Select "Delete" from the context menu

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `⌘ + N` | Create new note |
| `⌘ + Shift + N` | Create new folder |

## Tips

1. **Monospaced Font**: The editor uses a monospaced font for a clean, typewriter-like experience
2. **Preview**: Notes show a preview of their first line in the sidebar
3. **File Type Badge**: The current file type (.txt or .md) is displayed in the top-right corner
4. **Clean Interface**: The UI is minimal and distraction-free, focusing on your content

## Customization

Want to customize the app? Here are the key files to edit:

- **Colors & Theme**: [EditorView.swift](PxNotes/EditorView.swift)
- **Sidebar Layout**: [SidebarView.swift](PxNotes/SidebarView.swift)
- **App Icon**: Run `python3 generate_icons.py` to regenerate with your changes

## Troubleshooting

### Icons not showing?
Run the icon generator again:
```bash
python3 generate_icons.py
```

### App won't build?
Make sure you have:
- macOS 13.0 or later
- Xcode 15.0 or later

### Need to reset sample data?
The sample folders and notes are created in [PxNotesApp.swift](PxNotes/PxNotesApp.swift) in the `loadSampleData()` method.

## Future Enhancements

Ideas for extending PxNotes:
- [ ] Persistent storage (save to disk)
- [ ] Search functionality
- [ ] Rich text formatting for Markdown preview
- [ ] Multiple windows
- [ ] iCloud sync
- [ ] Dark mode customization
- [ ] Custom fonts and themes
- [ ] Tag system

Enjoy your simple, distraction-free note-taking! 📝✨
