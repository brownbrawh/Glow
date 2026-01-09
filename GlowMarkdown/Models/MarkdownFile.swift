import Foundation

struct MarkdownFile: Identifiable, Hashable {
    let id: URL
    let url: URL
    let name: String

    init(url: URL) {
        self.id = url
        self.url = url
        self.name = url.deletingPathExtension().lastPathComponent
    }

    var content: String {
        get throws {
            try String(contentsOf: url, encoding: .utf8)
        }
    }
}
