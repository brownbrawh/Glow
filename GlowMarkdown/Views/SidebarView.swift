import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var viewModel: SidebarViewModel

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.rootNodes.isEmpty {
                noFolderView
            } else {
                fileListView
            }

            Divider()

            bottomToolbar
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var noFolderView: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "folder.badge.questionmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("No Folder Selected")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("Open a folder or file to get started")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)

            VStack(spacing: 10) {
                Button {
                    viewModel.openFolderPicker()
                } label: {
                    Label("Open Folder", systemImage: "folder.badge.plus")
                        .frame(width: 140)
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)

                Button {
                    viewModel.openFilePicker()
                } label: {
                    Label("Open File", systemImage: "doc.badge.plus")
                        .frame(width: 140)
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)
            }

            Spacer()
        }
        .padding()
    }

    private var fileListView: some View {
        List {
            Section {
                ForEach(viewModel.rootNodes) { node in
                    FileTreeRow(node: node)
                }
            } header: {
                HStack {
                    Image(systemName: "folder.fill")
                        .foregroundStyle(.secondary)
                    Text(viewModel.currentFolderName)
                        .font(.headline)
                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
        .listStyle(.sidebar)
    }

    private var bottomToolbar: some View {
        HStack {
            Button {
                viewModel.openFolderPicker()
            } label: {
                Image(systemName: "folder.badge.plus")
            }
            .buttonStyle(.borderless)
            .help("Open Folder")

            Button {
                viewModel.openFilePicker()
            } label: {
                Image(systemName: "doc.badge.plus")
            }
            .buttonStyle(.borderless)
            .help("Open File")

            Spacer()

            Button {
                viewModel.refresh()
            } label: {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(.borderless)
            .help("Refresh")
            .disabled(viewModel.currentFolderURL == nil)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}
