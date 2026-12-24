// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BLEBridge",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/emqx/CocoaMQTT.git", from: "2.4.2")
    ],
    targets: [
        .executableTarget(
            name: "BLEBridge",
            dependencies: ["CocoaMQTT"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
