import SwiftUI
import SwiftSoup

@main
struct MacCopyApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        // Custom window size for Mac Apps
        .windowResizability(.contentSize)
        .defaultSize(width: 900, height: 600)
    }
}

struct RootView: View {
    @StateObject private var lang = LanguageManager.shared
    @State private var isSplashActive = true
    
    var body: some View {
        Group {
            if isSplashActive {
                SplashView(isPresented: $isSplashActive)
            } else {
                ContentView()
            }
        }
        .environmentObject(lang)
    }
}
