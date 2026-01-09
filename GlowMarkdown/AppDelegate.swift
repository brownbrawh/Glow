import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            let ext = url.pathExtension.lowercased()
            if ext == "md" || ext == "markdown" || ext == "mdown" || ext == "mkd" {
                NotificationCenter.default.post(
                    name: .openMarkdownFile,
                    object: url
                )
                break
            }
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // App launched
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
