# PxNotes - Simple macOS Notes App

A straightforward notes application for macOS with folder organization and drag-and-drop functionality.

## Features

- **Simple Text Editing**: Clean, distraction-free text editing similar to Notepad
- **Markdown Preview**: Beautiful GitHub-style markdown rendering with syntax highlighting
- **Folder Organization**: Organize your notes into folders
- **Drag & Drop**: Easily move notes between folders by dragging and dropping
- **File Support**: Open and save `.txt` and `.md` files
- **Keyboard Shortcuts**:
  - `Cmd + N`: Create new note
  - `Cmd + Shift + N`: Create new folder

## Project Structure

```
PxNotes/
├── PxNotes.xcodeproj/        # Xcode project file
├── PxNotes/
│   ├── PxNotesApp.swift       # Main app entry point
│   ├── ContentView.swift      # Main view container
│   ├── SidebarView.swift      # Sidebar with folders and notes
│   ├── EditorView.swift       # Text editor view
│   ├── Models/
│   │   ├── NoteModel.swift    # Note data model
│   │   └── FolderModel.swift  # Folder data model
│   ├── Assets.xcassets/       # App icons and assets
│   └── PxNotes.entitlements   # App permissions
└── README.md
```

## Building and Running

1. **Open in Xcode**:
   ```bash
   open PxNotes.xcodeproj
   ```

2. **Add Package Dependency**:
   - In Xcode, go to **File → Add Package Dependencies...**
   - Paste: `https://github.com/gonzalezreal/swift-markdown-ui`
   - Click **Add Package**

3. **Build and Run**:
   - Press `Cmd + R` in Xcode
   - Or select Product > Run from the menu

4. **Requirements**:
   - macOS 13.0 or later
   - Xcode 15.0 or later

## Usage

### Creating Notes
- Click the pencil icon in the sidebar or press `Cmd + N`
- Type your content in the editor
- The title and content are automatically saved

### Creating Folders
- Click the folder+ icon in the sidebar or press `Cmd + Shift + N`
- Double-click the folder name to rename it

### Moving Notes
- Drag a note from the list and drop it onto a folder to move it

### Using Markdown
- Change a note's file type to "Markdown (.md)" using the toolbar menu
- Click the "Preview" button to see beautifully rendered markdown
- Supports headers, lists, code blocks, links, images, and more

### Importing/Exporting
- Use the toolbar buttons to import existing `.txt` or `.md` files
- Export your notes to your file system

### Deleting Notes
- Right-click a note and select "Delete"

## Customization

The app uses a monospaced font for editing to give it a classic text editor feel. You can modify fonts, colors, and other UI elements in the Swift files.

## Generating Pixel Art Icons

Run the included Python script to generate simple pixel art icons:

```bash
python3 generate_icons.py
```

This will create icon files in the `PxNotes/Assets.xcassets/AppIcon.appiconset/` directory.

## License

This project is open source and available for personal or commercial use.
