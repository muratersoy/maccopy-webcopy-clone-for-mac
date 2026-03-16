import SwiftUI

struct SidebarView: View {
    @Binding var selection: NavigationItem?
    @EnvironmentObject var lang: LanguageManager
    
    var body: some View {
        List(selection: $selection) {
            Section(lang.localized("projects")) {
                NavigationLink(value: NavigationItem.newProject) {
                    Label(lang.localized("new_scan"), systemImage: "globe")
                }
            }
            
            Section(lang.localized("settings")) {
                NavigationLink(value: NavigationItem.rules) {
                    Label(lang.localized("scan_rules"), systemImage: "list.bullet.rectangle")
                }
                NavigationLink(value: NavigationItem.auth) {
                    Label(lang.localized("auth"), systemImage: "lock.shield")
                }
            }
        }
        .listStyle(SidebarListStyle())
        .navigationTitle("MacCopy")
    }
}
