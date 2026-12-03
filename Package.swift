// swift-tools-version: 6.0
import PackageDescription

// build.sh compiles this package and wraps the binary in SoloCast.app.
let package = Package(
    name: "SoloCast",
    platforms: [.macOS(.v13)],
    dependencies: [
        // The recorder and global hotkey for the mute shortcut.
        .package(url: "https://github.com/sindresorhus/KeyboardShortcuts", from: "3.1.0"),
    ],
    targets: [
        .executableTarget(
            name: "SoloCast",
            dependencies: ["KeyboardShortcuts"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
