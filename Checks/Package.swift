// swift-tools-version: 6.2

// Not a package to depend on: it compiles the skill's Swift against kadr and
// runs the export check it teaches. See Tools/snippets.py.

import PackageDescription

let package = Package(
    name: "SkillChecks",
    platforms: [.macOS(.v14), .iOS(.v17)],
    dependencies: [
        // Keep in step with Tools/kadr-version.
        .package(url: "https://github.com/SteliyanH/kadr.git", from: "1.4.0"),
    ],
    targets: [
        .target(name: "Snippets", dependencies: [.product(name: "Kadr", package: "kadr")]),
        .testTarget(name: "SnippetTests", dependencies: [.product(name: "Kadr", package: "kadr")]),
    ]
)
