// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "MacCopy",
    platforms: [
        .macOS(.v14) // SwiftUI ve SwiftSoup minimum limitleri için 14'e çıkarıldı
    ],
    dependencies: [
        .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.7.2")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .executableTarget(
            name: "MacCopy",
            dependencies: ["SwiftSoup"]
        ),
    ]
)
