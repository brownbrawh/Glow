import Foundation

class FileSystemService {
    private let markdownExtensions = Set(["md", "markdown", "mdown", "mkd"])

    func buildFileTree(from url: URL) -> [FileTreeNode] {
        let fileManager = FileManager.default
        var nodes: [FileTreeNode] = []

        do {
            let contents = try fileManager.contentsOfDirectory(
                at: url,
                includingPropertiesForKeys: [.isDirectoryKey, .nameKey],
                options: [.skipsHiddenFiles]
            )

            let sortedContents = contents.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }

            for itemURL in sortedContents {
                let resourceValues = try itemURL.resourceValues(forKeys: [.isDirectoryKey])
                let isDirectory = resourceValues.isDirectory ?? false

                if isDirectory {
                    let children = buildFileTree(from: itemURL)
                    if hasMarkdownFiles(children) {
                        nodes.append(FileTreeNode(
                            url: itemURL,
                            isDirectory: true,
                            children: children
                        ))
                    }
                } else if isMarkdownFile(itemURL) {
                    nodes.append(FileTreeNode(
                        url: itemURL,
                        isDirectory: false,
                        children: []
                    ))
                }
            }
        } catch {
            print("Error reading directory: \(error)")
        }

        return nodes
    }

    private func isMarkdownFile(_ url: URL) -> Bool {
        markdownExtensions.contains(url.pathExtension.lowercased())
    }

    private func hasMarkdownFiles(_ nodes: [FileTreeNode]) -> Bool {
        for node in nodes {
            if !node.isDirectory {
                return true
            }
            if hasMarkdownFiles(node.children) {
                return true
            }
        }
        return false
    }

    func findParentFolder(for fileURL: URL, in nodes: [FileTreeNode], rootURL: URL) -> URL? {
        let parentURL = fileURL.deletingLastPathComponent()
        if parentURL == rootURL || isDescendant(of: rootURL, url: parentURL) {
            return parentURL
        }
        return nil
    }

    private func isDescendant(of ancestor: URL, url: URL) -> Bool {
        url.path.hasPrefix(ancestor.path)
    }
}
