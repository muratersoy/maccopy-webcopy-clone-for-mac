import SwiftUI

struct AuthView: View {
    @EnvironmentObject var engine: EngineViewModel
    @EnvironmentObject var lang: LanguageManager
    
    var body: some View {
        Form {
            Section(header: Text("Basic Authentication (HTTP 401)").font(.headline)) {
                Text(lang.localized("auth_desc"))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 5)
                
                TextField(lang.localized("username"), text: $engine.authUser)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.bottom, 5)
                
                SecureField(lang.localized("password"), text: $engine.authPass)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
        }
        .padding()
        .navigationTitle(lang.localized("auth"))
    }
}

