import SwiftUI
import AppKit
import UniformTypeIdentifiers

@MainActor
class SidebarViewModel: ObservableObject {
    @Published var rootNodes: [FileTreeNode] = []
    @Published var currentFolderURL: URL?
    @Published var currentFolderName: String = ""
    @Published var selectedFile: MarkdownFile?
    @Published var expandedFolders: Set<URL> = []

    private let bookmarkService = BookmarkService()
    private let fileService = FileSystemService()

    init() {
        restoreLastFolder()
    }

    private func restoreLastFolder() {
        if let savedURL = bookmarkService.restoreBookmark() {
            loadFolder(savedURL)
        }
    }

    func openFolderPicker() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = "Select a folder containing Markdown files"
        panel.prompt = "Open"

        if panel.runModal() == .OK, let url = panel.url {
            do {
                try bookmarkService.saveBookmark(for: url)
                loadFolder(url)
            } catch {
                print("Failed to save bookmark: \(error)")
            }
        }
    }

    func openFilePicker() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.init(filenameExtension: "md")!, .init(filenameExtension: "markdown")!]
        panel.message = "Select a Markdown file"
        panel.prompt = "Open"

        if panel.runModal() == .OK, let url = panel.url {
            openFileAndShowFolder(url)
        }
    }

    func openFileAndShowFolder(_ fileURL: URL) {
        let parentFolder = fileURL.deletingLastPathComponent()
        do {
            try bookmarkService.saveBookmark(for: parentFolder)
            loadFolder(parentFolder)
            let file = MarkdownFile(url: fileURL)
            selectedFile = file
            expandToFile(fileURL)
        } catch {
            print("Failed to open file: \(error)")
        }
    }

    func loadFolder(_ url: URL) {
        currentFolderURL = url
        currentFolderName = url.lastPathComponent
        rootNodes = fileService.buildFileTree(from: url)
        selectedFile = nil
    }

    func selectFile(_ file: MarkdownFile) {
        selectedFile = file
    }

    func openFile(at url: URL) {
        guard let currentFolder = currentFolderURL else {
            let parentFolder = url.deletingLastPathComponent()
            do {
                try bookmarkService.saveBookmark(for: parentFolder)
                loadFolder(parentFolder)
            } catch {
                print("Failed to open file's parent folder: \(error)")
            }
            return
        }

        if url.path.hasPrefix(currentFolder.path) {
            let file = MarkdownFile(url: url)
            selectedFile = file
            expandToFile(url)
        } else {
            let parentFolder = url.deletingLastPathComponent()
            do {
                try bookmarkService.saveBookmark(for: parentFolder)
                loadFolder(parentFolder)
                let file = MarkdownFile(url: url)
                selectedFile = file
            } catch {
                print("Failed to open file's parent folder: \(error)")
            }
        }
    }

    private func expandToFile(_ fileURL: URL) {
        guard let rootURL = currentFolderURL else { return }

        var currentURL = fileURL.deletingLastPathComponent()
        while currentURL.path != rootURL.path && currentURL.path.hasPrefix(rootURL.path) {
            expandedFolders.insert(currentURL)
            currentURL = currentURL.deletingLastPathComponent()
        }
    }

    func toggleFolder(_ url: URL) {
        if expandedFolders.contains(url) {
            expandedFolders.remove(url)
        } else {
            expandedFolders.insert(url)
        }
    }

    func isFolderExpanded(_ url: URL) -> Bool {
        expandedFolders.contains(url)
    }

    func refresh() {
        guard let url = currentFolderURL else { return }
        rootNodes = fileService.buildFileTree(from: url)
    }
}
