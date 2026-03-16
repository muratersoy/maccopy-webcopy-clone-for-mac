import SwiftUI

struct SplashView: View {
    @EnvironmentObject var lang: LanguageManager
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 12) {
                Image(systemName: "square.and.arrow.down.on.square.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.blue)
                
                Text(lang.localized("splash_title"))
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                
                Text(lang.localized("splash_subtitle"))
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 40)
            
            VStack(spacing: 16) {
                HStack(spacing: 20) {
                    Button(action: {
                        lang.setLanguage(.tr)
                    }) {
                        Text("🇹🇷 Türkçe")
                            .font(.headline)
                            .frame(width: 120, height: 40)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(lang.currentLanguage == .tr ? .blue : .secondary.opacity(0.3))
                    
                    Button(action: {
                        lang.setLanguage(.en)
                    }) {
                        Text("🇬🇧 English")
                            .font(.headline)
                            .frame(width: 120, height: 40)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(lang.currentLanguage == .en ? .blue : .secondary.opacity(0.3))
                }
                
                Button(action: {
                    withAnimation {
                        isPresented = false
                    }
                }) {
                    Text(lang.localized("continue_btn"))
                        .font(.headline)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.top, 20)
            }
            
            Spacer()
        }
        .frame(minWidth: 600, minHeight: 450)
        .background(Color(NSColor.windowBackgroundColor))
    }
}
