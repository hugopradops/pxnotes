# PxNotes App Structure

## Visual Layout

```
┌─────────────────────────────────────────────────────────┐
│  PxNotes                                    ─  □  ✕     │  ← Window Title Bar
├──────────────┬──────────────────────────────────────────┤
│              │  Toolbar: 📄 💾 ⬆️                        │
│  📁 Notes    ├──────────────────────────────────────────┤
│   📄 Note 1  │  Title: ___________________________  TXT │  ← Title Field
│   📄 Note 2  ├──────────────────────────────────────────┤
│              │                                           │
│  📁 Personal │  ┌─────────────────────────────────────┐ │
│   📄 Ideas   │  │ Type your notes here...             │ │  ← Text Editor
│              │  │                                     │ │     (Monospaced Font)
│  📁 Work     │  │ Supports:                           │ │
│   📄 Tasks   │  │ - Plain text (.txt)                 │ │
│   📄 Meeting │  │ - Markdown (.md)                    │ │
│              │  │                                     │ │
│              │  │ Simple and straightforward!         │ │
│              │  │                                     │ │
│              │  └─────────────────────────────────────┘ │
│              │                                           │
│  [+ Note]    │                                           │
│  [+ Folder]  │                                           │
└──────────────┴───────────────────────────────────────────┘
    Sidebar         Editor Area
   (200px min)
```

## App Icon Design

The app uses pixel art style icons:

```
  ████████████
  █░░░░░░░░░█
  █░▓▓▓▓▓▓░█    ← Blue header (binding)
  █░▓░░░▓░█      with white dots
  █░░░░░░░░█
  █░─────░█      ← Gray text lines
  █░─────░█
  █░─────░█
  █░─────░█
  ████████████
   White paper
   with border
```

## Drag and Drop Flow

```
1. User clicks note:
   ┌─────────────┐
   │ 📄 Note 1   │  ← Selected
   └─────────────┘

2. Drags over folder:
   📁 Work         ← Drop target
   ↑
   │ 📄 Note 1    ← Dragging

3. Note moves to folder:
   📁 Work
    📄 Note 1     ← Now inside Work folder
```

## File Type Support

| Type | Extension | Icon | Description |
|------|-----------|------|-------------|
| Plain Text | .txt | 📄 | Simple text files |
| Markdown | .md | 📋 | Markdown formatted |

## Key Features

✅ **Implemented Features:**
- ✏️ Simple text editing (monospaced font)
- 📁 Folder organization
- 🎯 Drag and drop between folders
- 📄 .txt and .md file support
- 💾 Import/Export files
- ⌨️ Keyboard shortcuts (⌘+N, ⌘+Shift+N)
- 🎨 Pixel art app icon
- 🗑️ Delete notes (right-click menu)
- 👁️ Note preview in sidebar
- 🔄 Auto-save as you type

## Technology Stack

- **Language**: Swift 5.0
- **Framework**: SwiftUI
- **Platform**: macOS 13.0+
- **IDE**: Xcode 15.0+
- **Icons**: Generated with Python + PIL

## Project Files

```
PxNotes/
├── PxNotes.xcodeproj/          # Xcode project
├── PxNotes/
│   ├── PxNotesApp.swift        # App entry, data management
│   ├── ContentView.swift       # Main container view
│   ├── SidebarView.swift       # Folder & note list with drag/drop
│   ├── EditorView.swift        # Text editor with import/export
│   ├── Models/
│   │   ├── NoteModel.swift     # Note data structure
│   │   └── FolderModel.swift   # Folder data structure
│   ├── Assets.xcassets/
│   │   └── AppIcon.appiconset/ # Pixel art icons
│   └── PxNotes.entitlements    # App permissions
├── generate_icons.py           # Icon generator script
├── README.md                   # Full documentation
└── QUICKSTART.md               # Quick start guide
```
