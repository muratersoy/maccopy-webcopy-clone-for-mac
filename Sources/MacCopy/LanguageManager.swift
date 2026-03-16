import SwiftUI

enum AppLanguage: String {
    case en = "en"
    case tr = "tr"
}

@MainActor
class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    
    @Published var currentLanguage: AppLanguage = .tr
    
    // public init changed to private
    private init() {
        if let saved = UserDefaults.standard.string(forKey: "AppLanguage"), let lang = AppLanguage(rawValue: saved) {
            self.currentLanguage = lang
        }
    }
    
    func setLanguage(_ lang: AppLanguage) {
        currentLanguage = lang
        UserDefaults.standard.set(lang.rawValue, forKey: "AppLanguage")
    }
    
    func localized(_ key: String) -> String {
        let strings: [String: [AppLanguage: String]] = [
            "splash_title": [.tr: "MacCopy", .en: "MacCopy"],
            "splash_subtitle": [.tr: "webcopy clone for mac", .en: "webcopy clone for mac"],
            "select_language": [.tr: "Dil Seçtiğinizden Emin Olun / Select Language", .en: "Select Language / Dil Seçimi"],
            "projects": [.tr: "Projeler", .en: "Projects"],
            "new_scan": [.tr: "Yeni Tarama", .en: "New Scan"],
            "settings": [.tr: "Ayar ve Tercihler", .en: "Settings & Preferences"],
            "scan_rules": [.tr: "Tarama Kuralları", .en: "Scan Rules"],
            "auth": [.tr: "Kimlik Doğrulama", .en: "Authentication"],
            "please_select": [.tr: "Lütfen soldan bir işlem seçin", .en: "Please select an action from the left"],
            "dl_settings": [.tr: "İndirme Ayarları", .en: "Download Settings"],
            "save_location": [.tr: "Kayıt Konumu:", .en: "Save Location:"],
            "choose_folder": [.tr: "Klasörü Seç", .en: "Choose Folder"],
            "web_address": [.tr: "Web Adresi:", .en: "Web Address:"],
            "url_placeholder": [.tr: "örn: https://www.example.com", .en: "e.g., https://www.example.com"],
            "stop_scan": [.tr: "Taramayı Durdur", .en: "Stop Scan"],
            "start_scan": [.tr: "Taramayı Başlat", .en: "Start Scan"],
            "scan_stats": [.tr: "Tarama İstatistikleri", .en: "Scan Statistics"],
            "found_link": [.tr: "Bulunan Link:", .en: "Found Links:"],
            "dl_file": [.tr: "İndirilen Dosya:", .en: "Downloaded Files:"],
            "errors": [.tr: "Hatalar (404/500):", .en: "Errors (404/500):"],
            "logs": [.tr: "İşlem Kayıtları (Log)", .en: "Operation Logs"],
            "analyzing": [.tr: "Sayfalar analiz ediliyor...", .en: "Analyzing pages..."],
            "engine_controller": [.tr: "MacCopy", .en: "MacCopy"],
            "rules_desc": [.tr: "Tarama sırasında hangi linklerin dahil edileceğini veya es geçileceğini (Exclude) belirleyin.\nVirgülle ayırarak (örn: /wp-admin, .pdf, /etiket/) birden fazla anahtar kelime veya uzantı yazabilirsiniz.", .en: "Specify which links to include or bypass (Exclude) during the scan.\nYou can write multiple keywords or extensions separated by commas (e.g., /wp-admin, .pdf, /tag/)."],
            "exclude_words": [.tr: "Hariç Tutulan Kelimeler (Dışla)", .en: "Excluded Words (Exclude)"],
            "include_words": [.tr: "Sadece Bunları Dahil Et (İsteğe bağlı)", .en: "Only Include These (Optional)"],
            "auth_desc": [.tr: "Eğer kopyalamak istediğiniz sayfa şifre/kullanıcı adı ile korunuyorsa bilgileri girin. Tüm isteklere otomatik eklenecektir.", .en: "If the page you want to copy is protected by a password/username, enter the details. They will be added to all requests automatically."],
            "username": [.tr: "Kullanıcı Adı", .en: "Username"],
            "password": [.tr: "Şifre", .en: "Password"],
            "continue_btn": [.tr: "Devam Et", .en: "Continue"],
            // Logs
            "log_empty_url": [.tr: "HATA: URL boş olamaz!", .en: "ERROR: URL cannot be empty!"],
            "log_invalid_url": [.tr: "HATA: Geçersiz URL formatı!", .en: "ERROR: Invalid URL format!"],
            "log_user_stopped": [.tr: "Tarama kullanıcı tarafından durduruldu.", .en: "Scan stopped by user."],
            "log_folder_error": [.tr: "HATA: Klasör oluşturulamadı:", .en: "ERROR: Could not create folder:"],
            "log_engine_started": [.tr: "MacCopy Motoru (Offline Generator) Başlatıldı...", .en: "MacCopy Engine (Offline Generator) Started..."],
            "log_scan_completed": [.tr: "=== TARAMA TAMAMLANDI ===", .en: "=== SCAN COMPLETE ==="],
            "log_rule_excluded": [.tr: "KURAL HARIÇ TUTTU:", .en: "RULE EXCLUDED:"],
            "log_downloading": [.tr: "İndiriliyor:", .en: "Downloading:"],
            "log_http_error": [.tr: "HATA HTTP", .en: "ERROR HTTP"],
            "log_conn_error": [.tr: "HATA Bağlantı:", .en: "ERROR Connection:"],
            "log_target": [.tr: "Hedef:", .en: "Target:"],
            "log_save_dir": [.tr: "Kayıt Dizini:", .en: "Save Directory:"],
            // Alert
            "alert_title": [.tr: "Tarama Tamamlandı", .en: "Scan Completed"],
            "alert_message": [.tr: "İndirilen dosyaların bulunduğu klasörü açmak ister misiniz?", .en: "Would you like to open the folder where the files were downloaded?"],
            "alert_yes": [.tr: "Evet, Aç", .en: "Yes, Open"],
            "alert_no": [.tr: "Hayır", .en: "No"]
        ]
        
        return strings[key]?[currentLanguage] ?? key
    }
}
