# Glow - macOS Markdown Reader

## Project Overview

A minimal, beautiful, read-only Markdown viewer for macOS with a pink-accented dark theme. Built with SwiftUI and Apple's swift-markdown for proper AST-based rendering.

## Tech Stack

- **Language:** Swift 6
- **UI Framework:** SwiftUI
- **Target:** macOS 15.0+
- **Build System:** Swift Package Manager

## Dependencies

Defined in `Package.swift`:

| Package | URL | Purpose |
|---------|-----|---------|
| swift-markdown | `https://github.com/apple/swift-markdown` | AST-based Markdown parsing |
| Highlightr | `https://github.com/raspu/Highlightr` | Syntax highlighting for code blocks |

## Key Features

1. **Rich Markdown Rendering** - Full AST-based parsing with styled components
2. **Sidebar File Browser** - Open folders or individual .md files
3. **Folder Persistence** - Remembers last opened folder via security-scoped bookmarks
4. **Syntax Highlighting** - Code blocks with language-aware coloring (Atom One Dark/Light themes)
5. **Default App Registration** - Can be set as handler for .md files
6. **Dark/Light Mode** - Adapts to system appearance

## Supported Markdown Elements

- Headings (H1-H6) with different sizes and weights
- Paragraphs with proper line spacing
- **Bold**, *italic*, `inline code`, ~~strikethrough~~
- Links (styled blue with underline)
- Unordered and ordered lists with nesting
- Blockquotes with pink gradient border
- Tables with styled headers and alternating rows
- Code blocks with syntax highlighting and copy button
- Horizontal rules
- Images (placeholder text)

## Project Structure

```
GlowMarkdown/
├── Package.swift               # SPM dependencies
├── AppIcon.icns                # Pink glass app icon
├── GlowMarkdown/
│   ├── GlowMarkdownApp.swift   # @main App entry point
│   ├── AppDelegate.swift       # NSApplicationDelegate for file opens
│   ├── Models/
│   │   ├── MarkdownFile.swift  # File model (url, name, content)
│   │   └── FileTreeNode.swift  # Tree node for sidebar
│   ├── Views/
│   │   ├── ContentView.swift           # Main NavigationSplitView
│   │   ├── SidebarView.swift           # File browser sidebar
│   │   ├── FileTreeRow.swift           # Individual tree row
│   │   ├── MarkdownRendererView.swift  # Loading/error wrapper
│   │   ├── MarkdownContentView.swift   # Core Markdown rendering
│   │   └── EmptyStateView.swift        # Welcome/empty state
│   ├── ViewModels/
│   │   └── SidebarViewModel.swift      # File tree + folder management
│   ├── Services/
│   │   ├── FileSystemService.swift     # Directory scanning
│   │   └── BookmarkService.swift       # Security-scoped bookmarks
│   ├── Info.plist                      # Document types, UTIs
│   └── GlowMarkdown.entitlements       # Sandbox permissions
```

## Build Commands

```bash
# Build debug
swift build

# Build release
swift build -c release

# Create app bundle
mkdir -p Glow.app/Contents/MacOS
mkdir -p Glow.app/Contents/Resources
cp .build/debug/GlowMarkdown Glow.app/Contents/MacOS/GlowMarkdown
cp GlowMarkdown/Info.plist Glow.app/Contents/
cp AppIcon.icns Glow.app/Contents/Resources/

# Install to Applications
cp -R Glow.app /Applications/
```

## Code Architecture

### Markdown Rendering Pipeline

1. `MarkdownRendererView` - Handles loading state and errors
2. `MarkdownContentView` - Parses markdown string into AST using `Document(parsing:)`
3. `renderBlock()` - Switches on markup type, returns appropriate view
4. Individual views: `HeadingView`, `ParagraphView`, `CodeBlockCardView`, `TableCardView`, etc.

### Key Pattern: Inline Content Rendering

```swift
// InlineContentView recursively builds Text from inline elements
children.reduce(SwiftUI.Text("")) { result, child in
    result + renderInline(child)
}
```

### Security-Scoped Bookmarks

```swift
// Save folder access
let data = try url.bookmarkData(options: .withSecurityScope, ...)
UserDefaults.standard.set(data, forKey: "lastFolderBookmark")

// Restore on launch
let url = try URL(resolvingBookmarkData: data, options: .withSecurityScope, ...)
url.startAccessingSecurityScopedResource()
```

## Configuration Files

### Info.plist Keys
- `CFBundleDocumentTypes` - Registers as Markdown viewer
- `UTImportedTypeDeclarations` - Declares .md, .markdown, .mdown extensions
- `CFBundleIconFile` - References AppIcon.icns

### Entitlements
- `com.apple.security.app-sandbox` - Sandboxed app
- `com.apple.security.files.user-selected.read-only` - Read user-selected files
- `com.apple.security.files.bookmarks.app-scope` - Persist folder access

## Styling

- **Accent Color:** Pink (used for bullets, blockquote borders, code block headers)
- **Code Theme:** Atom One Dark (dark mode) / Atom One Light (light mode)
- **Max Content Width:** 850px for comfortable reading
- **Font Sizes:** H1=32, H2=26, H3=22, H4=18, H5=16, H6=14, Body=15

## Testing Checklist

- [x] App launches with empty state view
- [x] "Open Folder" opens folder picker
- [x] "Open File" opens file picker for .md files
- [x] Sidebar shows .md files in selected folder
- [x] Clicking file renders Markdown content
- [x] Headings render with correct sizes
- [x] Code blocks have syntax highlighting
- [x] Tables render with proper styling
- [x] Lists support nesting
- [x] Quit and relaunch remembers last folder
- [x] Dark/light mode adaptation

## Future Enhancements

- Edit mode with live preview
- Search within files
- Multiple tabs
- Export to PDF
- Custom themes
- Mermaid diagram support
