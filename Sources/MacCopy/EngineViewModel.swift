import SwiftUI
import Foundation
import SwiftSoup
import AppKit

@MainActor
class EngineViewModel: ObservableObject {
    @Published var targetURL: String = ""
    @Published var isCrawling: Bool = false
    @Published var foundLinksCount: Int = 0
    @Published var downloadedFilesCount: Int = 0
    @Published var errorCount: Int = 0
    @Published var logs: [String] = []
    @Published var showCompletionAlert: Bool = false
    
    // Ayarlar: Kurallar ve Auth
    @Published var excludeRules: String = ""
    @Published var includeRules: String = ""
    @Published var authUser: String = ""
    @Published var authPass: String = ""
    
    // Kullanıcının seçebileceği klasör
    @Published var customSaveDirectory: URL?
    
    // Tarama geçmişi ve devam eden indirmeler
    private var crawledURLs = Set<String>()
    private var baseHost: String = ""
    private var saveDirectory: URL?
    
    // Ayarlar
    private let userAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) MacCopy/1.0"
    
    // Klasör Seçme Kutusu (Native macOS)
    func chooseDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Klasörü Seç"
        panel.message = "İndirilen dosyaların kaydedileceği klasörü belirleyin."
        
        if panel.runModal() == .OK {
            self.customSaveDirectory = panel.url
        }
    }
    
    func startCrawling() async {
        let trimmedURL = targetURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedURL.isEmpty else {
            addLog(LanguageManager.shared.localized("log_empty_url"))
            return
        }
        
        var urlString = trimmedURL
        if !urlString.lowercased().hasPrefix("http://") && !urlString.lowercased().hasPrefix("https://") {
            urlString = "https://" + urlString
        }
        
        guard let url = URL(string: urlString), let host = url.host else {
            addLog(LanguageManager.shared.localized("log_invalid_url"))
            return
        }
        
        if isCrawling {
            isCrawling = false
            addLog(LanguageManager.shared.localized("log_user_stopped"))
            return
        }
        
        isCrawling = true
        foundLinksCount = 0
        downloadedFilesCount = 0
        errorCount = 0
        logs.removeAll()
        crawledURLs.removeAll()
        baseHost = host
        
        // Klasör oluşturma (Eğer seçildiyse onu kullan, yoksa Masaüstünü varsayılan yap)
        do {
            let baseFolder: URL
            if let customFolder = customSaveDirectory {
                baseFolder = customFolder
            } else {
                let desktop = try FileManager.default.url(for: .desktopDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
                baseFolder = desktop.appendingPathComponent("MacCopy_Downloads")
            }
            
            saveDirectory = baseFolder.appendingPathComponent(host)
            
            if !FileManager.default.fileExists(atPath: saveDirectory!.path) {
                try FileManager.default.createDirectory(at: saveDirectory!, withIntermediateDirectories: true)
            }
            addLog("\(LanguageManager.shared.localized("log_save_dir")) \(saveDirectory!.path)")
        } catch {
            addLog("\(LanguageManager.shared.localized("log_folder_error")) \(error.localizedDescription)")
            isCrawling = false
            return
        }
        
        addLog(LanguageManager.shared.localized("log_engine_started"))
        addLog("\(LanguageManager.shared.localized("log_target")) \(url.absoluteString)")
        
        await crawl(url: url)
        
        addLog(LanguageManager.shared.localized("log_scan_completed"))
        isCrawling = false
        showCompletionAlert = true
    }
    
    func openSavedDirectory() {
        if let dir = saveDirectory {
            NSWorkspace.shared.open(dir)
        }
    }
    
    private func crawl(url: URL) async {
        guard isCrawling else { return }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.fragment = nil
        // Sadece kendi hostu olan linkleri tara!
        guard let cleanUrl = components?.url, cleanUrl.host == baseHost else { return }
        
        let urlString = cleanUrl.absoluteString
        
        if crawledURLs.contains(urlString) { return }
        
        // Kural Kontrolü
        if !excludeRules.isEmpty {
            let excludes = excludeRules.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            for rule in excludes {
                if urlString.contains(rule) {
                    addLog("\(LanguageManager.shared.localized("log_rule_excluded")) \(urlString)")
                    return
                }
            }
        }
        
        if !includeRules.isEmpty {
            let includes = includeRules.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            var isIncluded = false
            for rule in includes {
                if urlString.contains(rule) {
                    isIncluded = true
                    break
                }
            }
            if !isIncluded {
                // Eğer sayfanın kendisi kök / veya rules dışı bir uzantıysa kurala uymaz, atlanır
                return
            }
        }
        
        crawledURLs.insert(urlString)
        
        addLog("\(LanguageManager.shared.localized("log_downloading")) \(cleanUrl.path.isEmpty ? "/" : cleanUrl.path)")
        
        do {
            var request = URLRequest(url: cleanUrl)
            request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
            request.timeoutInterval = 15
            
            if !authUser.isEmpty && !authPass.isEmpty {
                let loginString = String(format: "%@:%@", authUser, authPass)
                if let loginData = loginString.data(using: .utf8) {
                    let base64LoginString = loginData.base64EncodedString()
                    request.setValue("Basic \(base64LoginString)", forHTTPHeaderField: "Authorization")
                }
            }
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if !(200...299).contains(httpResponse.statusCode) {
                    addLog("\(LanguageManager.shared.localized("log_http_error")) \(httpResponse.statusCode) -> \(urlString)")
                    errorCount += 1
                    return
                }
                
                let contentType = httpResponse.value(forHTTPHeaderField: "Content-Type")?.lowercased() ?? ""
                
                if contentType.contains("text/html") {
                    if let htmlStr = String(data: data, encoding: .utf8) {
                        try await parseAndSaveHTML(html: htmlStr, sourceURL: cleanUrl)
                    } else {
                        try saveToDisk(data: data, url: cleanUrl)
                    }
                } else if contentType.contains("text/css") || cleanUrl.pathExtension.lowercased() == "css" {
                    if let cssStr = String(data: data, encoding: .utf8) {
                        try await parseAndSaveCSS(css: cssStr, sourceURL: cleanUrl)
                    } else {
                        try saveToDisk(data: data, url: cleanUrl)
                    }
                } else {
                    // Resim, JS vb. assetleri klasörleriyle kaydeder.
                    try saveToDisk(data: data, url: cleanUrl)
                }
            }
            
        } catch {
            addLog("\(LanguageManager.shared.localized("log_conn_error")) \(error.localizedDescription) -> \(urlString)")
            errorCount += 1
        }
    }
    
    private func parseAndSaveCSS(css: String, sourceURL: URL) async throws {
        // CSS içindeki url(...) yapılarını bulur (Fontlar, background image vs.)
        let pattern = #"url\(\s*(['"]?)(.*?)\1\s*\)"#
        let regex = try NSRegularExpression(pattern: pattern, options: .caseInsensitive)
        let nsString = css as NSString
        let results = regex.matches(in: css, options: [], range: NSRange(location: 0, length: nsString.length))
        
        var modifiedCSS = css
        var assetsToDownload: [URL] = []
        var replacements: [(String, String)] = []
        
        for match in results.reversed() { // Tersten değiştiriyoruz ki indexler kaymasın
            if match.numberOfRanges >= 3 {
                let fullMatch = nsString.substring(with: match.range)
                let assetPath = nsString.substring(with: match.range(at: 2)).trimmingCharacters(in: .whitespacesAndNewlines)
                
                // Base64 dataları ve dış linkleri geçelim
                if assetPath.hasPrefix("data:") { continue }
                
                // URL'i absolute yap
                if let assetURL = URL(string: assetPath, relativeTo: sourceURL)?.absoluteURL {
                    // Sadece host aynıysa indirilecekler listesine al
                    if assetURL.host == baseHost {
                        assetsToDownload.append(assetURL)
                        
                        // İçerideki yolu bizim sistemimizdeki relative path ile değiştir
                        var targetPath = assetURL.path
                        if targetPath.isEmpty || targetPath == "/" { targetPath = "/index.html" }
                        
                        // Kaynak (şu anki sayfa) path'i
                        var sourcePath = sourceURL.path
                        if sourcePath.isEmpty || sourcePath == "/" { sourcePath = "/index.html" }
                        
                        let relativePath = calculateRelativePath(from: sourcePath, to: targetPath)
                        let newMatch = "url('\(relativePath)')"
                        replacements.insert((fullMatch, newMatch), at: 0)
                    }
                }
            }
        }
        
        // CSS stringini modifiye et
        for (old, new) in replacements {
            modifiedCSS = modifiedCSS.replacingOccurrences(of: old, with: new)
        }
        
        // Modifiye edilmiş CSS'i diske yaz
        if let modifiedData = modifiedCSS.data(using: .utf8) {
            try saveToDisk(data: modifiedData, url: sourceURL)
        } else {
            // Encode başarısızsa orijinali yazalım garantisi olsun
            if let originalData = css.data(using: .utf8) {
                try saveToDisk(data: originalData, url: sourceURL)
            }
        }
        
        DispatchQueue.main.async {
            self.foundLinksCount += assetsToDownload.count
        }
        
        // Bulunan assetleri indir (Fontlar, iconlar vb.)
        for assetUrl in assetsToDownload {
            if isCrawling {
                await crawl(url: assetUrl)
            }
        }
    }
    
    private func parseAndSaveHTML(html: String, sourceURL: URL) async throws {
        let document = try SwiftSoup.parse(html, sourceURL.absoluteString)
        
        var nextUrlsToVisit: [URL] = []
        
        let aTags = try document.select("a[href]")
        for link in aTags.array() {
            let absHref = try link.attr("abs:href")
            if let nextUrl = validationAndRelativeMapping(tag: link, attribute: "href", absURL: absHref, sourceURL: sourceURL, isHTML: true) {
                nextUrlsToVisit.append(nextUrl)
            }
        }
        
        let imgTags = try document.select("img[src], source[srcset]")
        for img in imgTags.array() {
            let attr = img.hasAttr("src") ? "src" : "srcset"
            let absSrc = try img.attr("abs:\(attr)")
            if let nextUrl = validationAndRelativeMapping(tag: img, attribute: attr, absURL: absSrc, sourceURL: sourceURL, isHTML: false) {
                nextUrlsToVisit.append(nextUrl)
            }
        }
        
        let cssTags = try document.select("link[href]")
        for css in cssTags.array() {
            let absHref = try css.attr("abs:href")
            if let nextUrl = validationAndRelativeMapping(tag: css, attribute: "href", absURL: absHref, sourceURL: sourceURL, isHTML: false) {
                nextUrlsToVisit.append(nextUrl)
            }
        }
        
        let scriptTags = try document.select("script[src]")
        for script in scriptTags.array() {
            let absSrc = try script.attr("abs:src")
            if let nextUrl = validationAndRelativeMapping(tag: script, attribute: "src", absURL: absSrc, sourceURL: sourceURL, isHTML: false) {
                nextUrlsToVisit.append(nextUrl)
            }
        }
        
        // 5. INLINE STYLES (background-image: url(...) vs.)
        let inlineStyleTags = try document.select("[style]")
        let pattern = #"url\(\s*(['"]?)(.*?)\1\s*\)"#
        let regex = try NSRegularExpression(pattern: pattern, options: .caseInsensitive)
        
        for el in inlineStyleTags.array() {
            let styleAttr = try el.attr("style")
            let nsString = styleAttr as NSString
            let results = regex.matches(in: styleAttr, options: [], range: NSRange(location: 0, length: nsString.length))
            
            var modifiedStyle = styleAttr
            var replacements: [(String, String)] = []
            
            for match in results.reversed() {
                if match.numberOfRanges >= 3 {
                    let fullMatch = nsString.substring(with: match.range)
                    let assetPath = nsString.substring(with: match.range(at: 2)).trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    if assetPath.hasPrefix("data:") { continue }
                    
                    if let assetURL = URL(string: assetPath, relativeTo: sourceURL)?.absoluteURL {
                        if assetURL.host == baseHost {
                            nextUrlsToVisit.append(assetURL)
                            
                            var targetPath = assetURL.path
                            if targetPath.isEmpty || targetPath == "/" { targetPath = "/index.html" }
                            var sourcePath = sourceURL.path
                            if sourcePath.isEmpty || sourcePath == "/" { sourcePath = "/index.html" }
                            
                            let relativePath = calculateRelativePath(from: sourcePath, to: targetPath)
                            let newMatch = "url('\(relativePath)')"
                            replacements.insert((fullMatch, newMatch), at: 0)
                        }
                    }
                }
            }
            
            for (old, new) in replacements {
                modifiedStyle = modifiedStyle.replacingOccurrences(of: old, with: new)
            }
            try el.attr("style", modifiedStyle)
        }
        
        DispatchQueue.main.async {
            self.foundLinksCount += nextUrlsToVisit.count
        }
        
        // Modifiye edilmiş HTML'i kaydet (Tüm linkler sourceURL'ye göre relative oldu)
        let modifiedHTML = try document.outerHtml()
        if let data = modifiedHTML.data(using: .utf8) {
            try saveToDisk(data: data, url: sourceURL, isHTML: true)
        }
        
        for nextUrl in nextUrlsToVisit {
            if isCrawling {
                await crawl(url: nextUrl)
            }
        }
    }
    
    /// Offline site linklerini gerçekte bir HTTP sunucusu olmadan (file:// protokolünde diske basıldığında)
    /// çalışması için bulunduğumuz sayfanın hiyerarşisine göre relatif (../ veya ./) hale çevirir.
    private func validationAndRelativeMapping(tag: Element, attribute: String, absURL: String, sourceURL: URL, isHTML: Bool) -> URL? {
        guard let targetURL = URL(string: absURL) else { return nil }
        
        // CSS, JS, Image gibi dosyaların farklı bağlantı formatlarını (query parametreleri gibi) temizle
        var urlComponents = URLComponents(url: targetURL, resolvingAgainstBaseURL: false)
        urlComponents?.query = nil
        urlComponents?.fragment = nil
        guard let cleanTargetURL = urlComponents?.url else { return nil }
        
        if cleanTargetURL.host == baseHost {
            do {
                // Modifiye edilecek path
                var targetPath = cleanTargetURL.path
                if targetPath.isEmpty || targetPath == "/" {
                    targetPath = "/index.html"
                } else if isHTML && !targetPath.contains(".") && !cleanTargetURL.hasDirectoryPath {
                    targetPath += ".html"
                }
                
                // Kaynak (şu anki sayfa) path'i
                var sourcePath = sourceURL.path
                if sourcePath.isEmpty || sourcePath == "/" {
                    sourcePath = "/index.html"
                } else if !sourcePath.contains(".") && !sourceURL.hasDirectoryPath {
                    sourcePath += ".html"
                }
                
                // İki dosya dizini arasındaki relatif geçişi (../) hesapla
                let relativePath = calculateRelativePath(from: sourcePath, to: targetPath)
                
                // Etikete yansıt
                try tag.attr(attribute, relativePath)
                
                return cleanTargetURL
            } catch {
                return nil
            }
        }
        return nil
    }
    
    // /hakkimizda/index.html -> /css/style.css için -> ../css/style.css üretir
    private func calculateRelativePath(from source: String, to target: String) -> String {
        var sourceComponents = source.components(separatedBy: "/").filter { !$0.isEmpty }
        let targetComponents = target.components(separatedBy: "/").filter { !$0.isEmpty }
        
        // Source dosyanın kendisini atıp bulunduğu klasör konumuna geç
        if !sourceComponents.isEmpty, sourceComponents.last!.contains(".") {
            sourceComponents.removeLast()
        }
        
        // İki path arasındaki ortak ata (common prefix) nerede biter
        var commonPrefixCount = 0
        let minCount = min(sourceComponents.count, targetComponents.count)
        
        while commonPrefixCount < minCount && sourceComponents[commonPrefixCount] == targetComponents[commonPrefixCount] {
            commonPrefixCount += 1
        }
        
        // Geri çıkma seviyesi (../)
        var relativePath = ""
        let upDirs = sourceComponents.count - commonPrefixCount
        if upDirs > 0 {
            for _ in 0..<upDirs {
                relativePath += "../"
            }
        } else {
            relativePath += "./"
        }
        
        // İleri gitme seviyesi (Kalan target componentleri ekle)
        let forwardPath = targetComponents[commonPrefixCount...].joined(separator: "/")
        relativePath += forwardPath
        
        return relativePath
    }
    
    private func saveToDisk(data: Data, url: URL, isHTML: Bool = false) throws {
        guard let baseDir = saveDirectory else { return }
        
        // Query parametrelerini (.css?v=1.2 gibi) temizle çünkü lokal diske soru işaretli dosya kaydedilemez
        var urlComp = URLComponents(url: url, resolvingAgainstBaseURL: false)
        urlComp?.query = nil
        urlComp?.fragment = nil
        guard let cleanUrl = urlComp?.url else { return }
        
        var path = cleanUrl.path
        if path.isEmpty || path == "/" {
            path = "/index.html"
        } else if isHTML && !path.hasSuffix(".html") && !path.hasSuffix(".htm") {
            // Eğer uzantısız bir ana klasör ise /about  -> /about.html yap
            path += ".html"
        } else if !isHTML && !path.contains(".") {
            // Bir hata olmaması adına binary assetlerin uzantısı eksikse
            path += ".bin"
        }
        
        if path.hasPrefix("/") {
            path.removeFirst()
        }
        
        // UTF8 desteklemeyen OS string pathleri için encoding problemi çözer
        guard let safePath = path.removingPercentEncoding else { return }
        
        let fileURL = baseDir.appendingPathComponent(safePath)
        let directoryURL = fileURL.deletingLastPathComponent()
        
        if !FileManager.default.fileExists(atPath: directoryURL.path) {
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
        
        try data.write(to: fileURL, options: .atomic)
        
        DispatchQueue.main.async {
            self.downloadedFilesCount += 1
        }
    }
    
    private func addLog(_ message: String) {
        let time = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        logs.insert("[\(time)] \(message)", at: 0)
        
        if logs.count > 300 {
            logs.removeLast()
        }
    }
}
