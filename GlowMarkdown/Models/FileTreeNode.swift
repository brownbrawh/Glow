import Foundation

struct FileTreeNode: Identifiable, Hashable {
    let id: URL
    let url: URL
    let name: String
    let isDirectory: Bool
    var children: [FileTreeNode]

    var markdownFile: MarkdownFile? {
        isDirectory ? nil : MarkdownFile(url: url)
    }

    init(url: URL, isDirectory: Bool, children: [FileTreeNode] = []) {
        self.id = url
        self.url = url
        self.name = url.lastPathComponent
        self.isDirectory = isDirectory
        self.children = children
    }

    static func == (lhs: FileTreeNode, rhs: FileTreeNode) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
