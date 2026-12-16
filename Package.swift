// swift-tools-version: 6.2
import PackageDescription
let package = Package(
    name: "KokoroReplies",
    platforms: [.macOS(.v15)],
    dependencies: [.package(url: "https://github.com/mattmireles/kokoro-coreml", revision: "a95785c274eb0de623166ce17edf7481b1637134")],
    targets: [.executableTarget(name: "KokoroReplies", dependencies: [.product(name: "KokoroTTS", package: "kokoro-coreml")])],
    swiftLanguageModes: [.v5]
)
