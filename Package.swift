// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "GlowMarkdown",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "GlowMarkdown", targets: ["GlowMarkdown"])
    ],
    dependencies: [
        .package(url: "https://github.com/raspu/Highlightr.git", from: "2.2.1"),
        .package(url: "https://github.com/apple/swift-markdown.git", from: "0.4.0"),
    ],
    targets: [
        .executableTarget(
            name: "GlowMarkdown",
            dependencies: [
                "Highlightr",
                .product(name: "Markdown", package: "swift-markdown"),
            ],
            path: "GlowMarkdown"
        )
    ]
)
