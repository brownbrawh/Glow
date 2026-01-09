import SwiftUI

@main
struct GlowMarkdownApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var sidebarViewModel = SidebarViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(sidebarViewModel)
                .frame(minWidth: 700, minHeight: 500)
        }
        .windowStyle(.automatic)
        .defaultSize(width: 1000, height: 700)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open File...") {
                    sidebarViewModel.openFilePicker()
                }
                .keyboardShortcut("o", modifiers: .command)

                Button("Open Folder...") {
                    sidebarViewModel.openFolderPicker()
                }
                .keyboardShortcut("o", modifiers: [.command, .shift])
            }

            CommandGroup(after: .newItem) {
                Divider()

                Button("Refresh") {
                    sidebarViewModel.refresh()
                }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(sidebarViewModel.currentFolderURL == nil)
            }
        }
    }
}
