// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DiskVisual",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "DiskVisual",
            path: "DiskVisual"
        )
    ]
)
