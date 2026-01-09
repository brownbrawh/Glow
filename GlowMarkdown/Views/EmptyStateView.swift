import SwiftUI

struct EmptyStateView: View {
    @EnvironmentObject var sidebarViewModel: SidebarViewModel

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 72, weight: .thin))
                .foregroundStyle(.tertiary)

            VStack(spacing: 8) {
                Text("Select a Markdown File")
                    .font(.title2)
                    .fontWeight(.medium)

                Text("Choose a file from the sidebar to view its contents,\nor open a folder containing Markdown files.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 400)
            }

            if sidebarViewModel.currentFolderURL == nil {
                Button {
                    sidebarViewModel.openFolderPicker()
                } label: {
                    Label("Open Folder", systemImage: "folder.badge.plus")
                        .font(.body)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
    }
}
