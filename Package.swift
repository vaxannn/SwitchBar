// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SwitchBar",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "SwitchBar"
        )
    ]
)
