import SwiftUI

@main
struct AuvalysIOSApp: App {
    @StateObject private var library = AudioLibrary()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
        }
    }
}
