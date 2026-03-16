import SwiftUI

struct RulesView: View {
    @EnvironmentObject var engine: EngineViewModel
    @EnvironmentObject var lang: LanguageManager
    
    var body: some View {
        Form {
            Section(header: Text(lang.localized("scan_rules")).font(.headline)) {
                Text(lang.localized("rules_desc"))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 5)
                
                TextField(lang.localized("exclude_words"), text: $engine.excludeRules)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.bottom, 5)
                
                TextField(lang.localized("include_words"), text: $engine.includeRules)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
        }
        .padding()
        .navigationTitle(lang.localized("scan_rules"))
    }
}

