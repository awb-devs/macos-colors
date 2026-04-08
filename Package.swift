// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "Colors",
    platforms: [
        .macOS(.v10_15)
    ],
    products: [
        .executable(
            name: "colors",
            targets: ["Colors"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.3.0")
    ],
    targets: [
        .executableTarget(
            name: "Colors",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser")
            ],
            path: ".",
            sources: ["colors.swift"])
    ]
)
