// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "youtube_player_iframe",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "youtube-player-iframe", targets: ["youtube_player_iframe"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "youtube_player_iframe",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)
