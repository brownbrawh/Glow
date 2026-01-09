# Glow

A minimal, beautiful Markdown reader for macOS.

![macOS](https://img.shields.io/badge/macOS-15.0+-blue)
![Swift](https://img.shields.io/badge/Swift-6-orange)
![License](https://img.shields.io/badge/license-MIT-green)

## Features

- **Beautiful Rendering** - Clean, readable Markdown with proper typography
- **Syntax Highlighting** - Code blocks with language-aware coloring
- **File Browser** - Sidebar to navigate folders of Markdown files
- **Remembers State** - Automatically reopens your last folder
- **Dark & Light Mode** - Adapts to your system appearance
- **Native macOS** - Built with SwiftUI for a native experience

## Screenshots

*Open a folder of Markdown files and browse them with a beautiful rendered view.*

## Supported Markdown

| Element | Support |
|---------|---------|
| Headings (H1-H6) | ✅ |
| Bold, Italic, Strikethrough | ✅ |
| Inline Code | ✅ |
| Links | ✅ |
| Ordered Lists | ✅ |
| Unordered Lists | ✅ |
| Nested Lists | ✅ |
| Blockquotes | ✅ |
| Code Blocks | ✅ (with syntax highlighting) |
| Tables | ✅ |
| Horizontal Rules | ✅ |
| Images | ⚠️ (placeholder only) |

## Installation

### Option 1: Build from Source

**Requirements:**
- macOS 15.0 or later
- Xcode 16+ or Swift 6 toolchain

```bash
# Clone the repository
git clone https://github.com/brownbrawh/Glow.git
cd Glow

# Build the app
swift build -c release

# Create the app bundle
mkdir -p Glow.app/Contents/MacOS
mkdir -p Glow.app/Contents/Resources
cp .build/release/GlowMarkdown Glow.app/Contents/MacOS/GlowMarkdown
cp GlowMarkdown/Info.plist Glow.app/Contents/
cp AppIcon.icns Glow.app/Contents/Resources/

# Install to Applications (optional)
cp -R Glow.app /Applications/
```

### Option 2: Download Release

Download the latest `Glow.app` from the [Releases](https://github.com/brownbrawh/Glow/releases) page and drag it to your Applications folder.

## Usage

### Opening Files

1. **Open a Folder:** Use `File > Open Folder...` (⌘⇧O) to select a folder containing Markdown files
2. **Open a File:** Use `File > Open File...` (⌘O) to open a single Markdown file
3. **Browse:** Click files in the sidebar to view them
4. **Refresh:** Use `File > Refresh` (⌘R) to reload the file list

### Setting as Default App

To make Glow your default Markdown viewer:

1. Right-click any `.md` file in Finder
2. Select "Get Info"
3. Under "Open With", select "Glow"
4. Click "Change All..." to apply to all Markdown files

### Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| ⌘O | Open File |
| ⌘⇧O | Open Folder |
| ⌘R | Refresh |
| ⌘Q | Quit |

## Project Structure

```
GlowMarkdown/
├── Package.swift                 # Swift Package Manager config
├── AppIcon.icns                  # App icon
├── README.md                     # This file
├── CLAUDE.md                     # Development notes
└── GlowMarkdown/
    ├── GlowMarkdownApp.swift     # App entry point
    ├── AppDelegate.swift         # File open handling
    ├── Info.plist                # App configuration
    ├── GlowMarkdown.entitlements # Sandbox permissions
    ├── Models/
    │   ├── MarkdownFile.swift    # File model
    │   └── FileTreeNode.swift    # Tree structure
    ├── Views/
    │   ├── ContentView.swift           # Main layout
    │   ├── SidebarView.swift           # File browser
    │   ├── FileTreeRow.swift           # Tree row
    │   ├── MarkdownRendererView.swift  # Render wrapper
    │   ├── MarkdownContentView.swift   # Markdown rendering
    │   └── EmptyStateView.swift        # Welcome screen
    ├── ViewModels/
    │   └── SidebarViewModel.swift      # File management
    └── Services/
        ├── FileSystemService.swift     # Directory scanning
        └── BookmarkService.swift       # Folder persistence
```

## Dependencies

| Package | Purpose |
|---------|---------|
| [swift-markdown](https://github.com/apple/swift-markdown) | Apple's Markdown parser |
| [Highlightr](https://github.com/raspu/Highlightr) | Syntax highlighting |

## Development

### Building

```bash
# Debug build
swift build

# Release build
swift build -c release

# Run directly
swift run
```

### Architecture

Glow uses Apple's `swift-markdown` library to parse Markdown into an Abstract Syntax Tree (AST). Each node type is rendered by a dedicated SwiftUI view:

- `HeadingView` - H1-H6 with scaled typography
- `ParagraphView` - Body text with line spacing
- `InlineContentView` - Bold, italic, code, links
- `UnorderedListView` / `OrderedListView` - Lists with nesting
- `BlockQuoteView` - Styled quotes with pink border
- `TableCardView` - Tables with headers and styling
- `CodeBlockCardView` - Syntax-highlighted code with copy button

### Adding New Markdown Elements

1. Add a case to `renderBlock()` in `MarkdownContentView.swift`
2. Create a new view for the element
3. Style appropriately for dark/light modes

## Customization

### Changing Colors

The app uses pink as its accent color. To change it, search for `.pink` in `MarkdownContentView.swift` and replace with your preferred color.

### Changing Fonts

Font sizes are defined in `HeadingView` and can be adjusted:
- H1: 32pt bold
- H2: 26pt bold
- H3: 22pt semibold
- H4: 18pt semibold
- H5: 16pt semibold
- H6: 14pt semibold
- Body: 15pt regular

### Code Themes

The app uses Atom One Dark/Light themes. To change, modify `highlightr?.setTheme(to:)` in `CodeBlockCardView`.

## Known Limitations

- **Images:** Currently shows placeholder text instead of rendering images
- **HTML:** Raw HTML blocks are shown as monospace text
- **Task Lists:** Not yet supported (renders as regular lists)
- **Footnotes:** Not supported
- **Math/LaTeX:** Not supported

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [Apple swift-markdown](https://github.com/apple/swift-markdown) - Markdown parsing
- [Highlightr](https://github.com/raspu/Highlightr) - Syntax highlighting
- Built with SwiftUI and love

---

Made with ❤️ for Markdown lovers
