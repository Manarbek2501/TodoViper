// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "TodoVIPER",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "TodoVIPER",
            targets: ["TodoVIPER"]
        ),
    ],
    targets: [
        .target(
            name: "TodoVIPER",
            swiftSettings: [
                .unsafeFlags(["-swift-version", "5"])
            ]
        ),
        .testTarget(
            name: "TodoVIPERTests",
            dependencies: ["TodoVIPER"]
        ),
    ]
)
