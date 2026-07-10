// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "LocalReadCore",
    platforms: [.macOS(.v13), .iOS(.v17)],
    products: [
        .library(name: "LocalReadCore", targets: ["LocalReadCore"])
    ],
    targets: [
        .target(
            name: "LocalReadCore",
            path: "LocalRead/Core"
        ),
        .testTarget(
            name: "LocalReadCoreTests",
            dependencies: ["LocalReadCore"],
            path: "Tests/LocalReadCoreTests"
        )
    ]
)
