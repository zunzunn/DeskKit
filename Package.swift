// swift-tools-version: 5.10
import PackageDescription
let package = Package(name: "DeskKit", platforms: [.macOS(.v14)], targets: [
    .executableTarget(name: "DeskKit", path: "Sources")
])
