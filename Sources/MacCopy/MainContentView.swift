import SwiftUI

struct MainContentView: View {
    @EnvironmentObject var engine: EngineViewModel
    @EnvironmentObject var lang: LanguageManager
    
    var body: some View {
        VStack {
            // Proje Ayarları Paneli
            GroupBox(lang.localized("dl_settings")) {
                VStack(spacing: 12) {
                    HStack {
                        Text(lang.localized("save_location"))
                            .bold()
                        
                        Text(engine.customSaveDirectory?.path ?? "Masaüstü / MacCopy_Downloads")
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        
                        Spacer()
                        
                        Button(lang.localized("choose_folder")) {
                            engine.chooseDirectory()
                        }
                        .buttonStyle(.bordered)
                        .disabled(engine.isCrawling)
                    }
                    
                    HStack {
                        Text(lang.localized("web_address"))
                            .bold()
                        
                        TextField(lang.localized("url_placeholder"), text: $engine.targetURL)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .disabled(engine.isCrawling)
                    }
                }
                .padding(8)
            }
            .padding([.top, .horizontal])
            
            // Başlat/Durdur Butonu
            Button(action: {
                Task {
                    await engine.startCrawling()
                }
            }) {
                Text(engine.isCrawling ? lang.localized("stop_scan") : lang.localized("start_scan"))
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .tint(engine.isCrawling ? .red : .blue)
            .padding(.horizontal)
            
            Divider()
                .padding(.vertical, 8)
            
            HStack {
                VStack(alignment: .leading) {
                    Text(lang.localized("scan_stats"))
                        .font(.headline)
                        .padding(.bottom, 5)
                    
                    Text("\(lang.localized("found_link")) \(engine.foundLinksCount)")
                    Text("\(lang.localized("dl_file")) \(engine.downloadedFilesCount)")
                    Text("\(lang.localized("errors")) \(engine.errorCount)")
                    
                    Spacer()
                }
                .frame(width: 200)
                .padding()
                
                Divider()
                
                VStack(alignment: .leading) {
                    Text(lang.localized("logs"))
                        .font(.headline)
                        .padding(.bottom, 5)
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(engine.logs, id: \.self) { log in
                                Text(log)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundColor(log.contains("HATA") ? .red : .primary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .background(Color(.textBackgroundColor))
                    .cornerRadius(8)
                }
                .padding()
            }
            
            if engine.isCrawling {
                ProgressView(lang.localized("analyzing"))
                    .padding()
            }
        }
        .navigationTitle(lang.localized("engine_controller"))
        .alert(isPresented: $engine.showCompletionAlert) {
            Alert(
                title: Text(lang.localized("alert_title")),
                message: Text(lang.localized("alert_message")),
                primaryButton: .default(Text(lang.localized("alert_yes"))) {
                    engine.openSavedDirectory()
                },
                secondaryButton: .cancel(Text(lang.localized("alert_no")))
            )
        }
    }
}

