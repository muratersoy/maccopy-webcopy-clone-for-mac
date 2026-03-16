import SwiftUI

enum NavigationItem: Hashable {
    case newProject
    case rules
    case auth
}

struct ContentView: View {
    @StateObject private var engine = EngineViewModel()
    @EnvironmentObject var lang: LanguageManager
    @State private var selection: NavigationItem? = .newProject
    
    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selection)
        } detail: {
            switch selection {
            case .newProject:
                MainContentView()
            case .rules:
                RulesView()
            case .auth:
                AuthView()
            case .none:
                Text(lang.localized("please_select"))
                    .foregroundColor(.secondary)
            }
        }
        .environmentObject(engine)
        .frame(minWidth: 800, minHeight: 600)
    }
}
