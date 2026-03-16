# MacCopy 🕸️

**A Native macOS Web Crawler & Offline Website Downloader** (Clone of Cyotek WebCopy)

MacCopy is a robust and fully native macOS application built with **SwiftUI** and **Swift Concurrency** (async/await). It allows you to download full websites to your local disk, completely rewriting external structures, internal HTML tags, CSS files, and styles to work purely **offline** without breaking any links or dependencies.

## Key Features 🚀

- **100% Native macOS UI**: Built strictly with SwiftUI, optimized for macOS 14+. No Electron, no terminal dependencies. Runs cleanly as an elegant `.app`.
- **Intelligent Offline Relative Mapper**: Replaces absolute paths like `https://domain.com/css/app.css` to sophisticated relative offline paths like `../../css/app.css`, so you can just open `index.html` from your desktop and browse the copy.
- **Full Media Support**: Parses and downloads `<img>`, CSS background images (`url(...)`), `<source>` (srcset), and inline `[style]` backgrounds.
- **Deep CSS Parsing**: Uses Regex to look inside `.css` files, finding fonts, icons, and background images, downloading them and dynamically rewriting your local `.css` file to point accurately.
- **Rule Engine**: You can specifically Include/Exclude paths or file extensions (e.g. bypass `/wp-admin` or `.pdf` files).
- **HTTP Basic Authentication**: Features a built-in login tool for websites protected with `HTTP 401 Unauthorized` prompts.
- **Multilingual Support**: Fully localized into English and Turkish natively out of the box.

## App Architecture 🏗

* `MacCopyApp.swift`: App Entry point handling window size and rendering `RootView`.
* `LanguageManager.swift`: A Singleton environment object managing system-wide localization features without restarting the app.
* `SplashView.swift`: Preload welcome screen where users first pick their preferred language.
* `ContentView.swift` & `SidebarView.swift`: `NavigationSplitView` architecture grouping core screens.
* **`EngineViewModel.swift`**: The **Core Engine**. Contains URLSession algorithms, recursive `crawl()` cycle, `SwiftSoup` HTML DOM manipulators, Regex CSS parsers. All the heavy lifting, link replacements setup, rule filtering, and disk write operations happen here.
* `RulesView.swift`: Form layout to assign rule settings to `EngineViewModel`.
* `AuthView.swift`: Form layout to assign HTTP basic authorization setup to `EngineViewModel`.

## How It Works 🛠

1. Enter a valid `targetURL`. (e.g. `https://example.com`)
2. Select an output directory (Default: `Desktop/MacCopy_Downloads/example.com`).
3. Press **Start Scan**.
4. The system triggers `EngineViewModel.crawl(url:)`. A recursive asynchronous task is ignited.
5. All `.html` files go into the `SwiftSoup` parser, mapping `<a href>`, `<img src>`, `<link href>`, `<script src>` arrays.
6. Absolute paths are sent to `calculateRelativePath`, making sure that no matter how deep an HTML/CSS is nested locally, it finds its assets properly (via `../` or `./`).
7. CSS files are matched with a Regular Expression to scrape binary fonts (`.woff2`, `.ttf`) and backgrounds.
8. Each valid item is enqueued recursively until the entire `targetURL`'s root domain matches are downloaded locally.

## Setup & Use

### 📥 Direct Download (Ready to use)
You can directly download the fully compiled and native macOS app from the repository:
[📦 **Download MacCopy.app (ZIP)**](https://raw.githubusercontent.com/muratersoy/maccopy-webcopy-clone-for-mac/main/MacCopy.zip)

1. Extract the downloaded `MacCopy.zip`.
2. Move `MacCopy.app` to your **Applications** folder.
3. Because the app is not signed with an Apple Developer Account, macOS might block it.
   *(In Turkish macOS: "“MacCopy” hasar görmüş olduğu için açılamıyor. Onu Çöp Sepeti’ne taşımalısınız.")*
4. Open **Terminal** and run the following command to bypass Gatekeeper:
   ```bash
   xattr -cr /Applications/MacCopy.app
   ```
5. You can now open the app normally!

---

### 💻 Build it yourself
Open the Xcode project or build the Swift file directly:

```bash
swift build -c release
```

Then drop the executable inside your `.app/Contents/MacOS/` bundle and you are good to go!
