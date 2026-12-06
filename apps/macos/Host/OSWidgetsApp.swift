import SwiftUI

@main
struct OSWidgetsApp: App {
    var body: some Scene {
        MenuBarExtra("OS Widgets", systemImage: "square.grid.2x2") {
            Text("OS Widgets")
            Divider()
            Button("Quit") { NSApplication.shared.terminate(nil) }
        }
    }
}
