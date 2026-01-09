import SwiftUI

struct MarkdownRendererView: View {
    let file: MarkdownFile
    @State private var content: String = ""
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        Group {
            if isLoading {
                loadingView
            } else if let error = errorMessage {
                errorView(error)
            } else {
                ScrollView {
                    MarkdownContentView(markdown: content)
                        .padding(.horizontal, 48)
                        .padding(.vertical, 32)
                        .frame(maxWidth: 850, alignment: .leading)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .background(Color(nsColor: .textBackgroundColor))
        .navigationTitle(file.name)
        .task(id: file.url) {
            await loadContent()
        }
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("Loading...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.orange)

            Text("Error Loading File")
                .font(.headline)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func loadContent() async {
        isLoading = true
        errorMessage = nil

        do {
            content = try file.content
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
