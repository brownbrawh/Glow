import SwiftUI

struct FileTreeRow: View {
    let node: FileTreeNode
    @EnvironmentObject var viewModel: SidebarViewModel

    private var isSelected: Bool {
        viewModel.selectedFile?.url == node.url
    }

    var body: some View {
        if node.isDirectory {
            folderRow
        } else {
            fileRow
        }
    }

    private var folderRow: some View {
        DisclosureGroup(
            isExpanded: Binding(
                get: { viewModel.isFolderExpanded(node.url) },
                set: { _ in viewModel.toggleFolder(node.url) }
            )
        ) {
            ForEach(node.children) { child in
                FileTreeRow(node: child)
            }
        } label: {
            Label {
                Text(node.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
            } icon: {
                Image(systemName: "folder.fill")
                    .foregroundStyle(.blue)
            }
        }
    }

    private var fileRow: some View {
        HStack {
            Label {
                Text(node.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
            } icon: {
                Image(systemName: "doc.text.fill")
                    .foregroundStyle(isSelected ? .white : .pink)
            }
            Spacer()
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(isSelected ? Color.accentColor : Color.clear)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if let file = node.markdownFile {
                viewModel.selectFile(file)
            }
        }
    }
}
