// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SimpleDock",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "SimpleDock",
            path: "Sources/SimpleDock",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "SimpleDockTests",
            dependencies: ["SimpleDock"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
