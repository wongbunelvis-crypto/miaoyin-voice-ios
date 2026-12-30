import SwiftUI

@main
struct MiaoYinApp: App {
    @StateObject private var voice = VoiceEngine()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(voice)
                .preferredColorScheme(.dark)
        }
    }
}
