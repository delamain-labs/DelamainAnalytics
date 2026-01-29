// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "DelamainAnalytics",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .watchOS(.v10),
        .tvOS(.v17),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "DelamainAnalytics",
            targets: ["DelamainAnalytics"]
        )
    ],
    targets: [
        .target(
            name: "DelamainAnalytics",
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]
        ),
        .testTarget(
            name: "DelamainAnalyticsTests",
            dependencies: ["DelamainAnalytics"]
        )
    ]
)
