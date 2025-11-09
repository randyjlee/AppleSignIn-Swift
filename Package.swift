// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "EmailApp",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "EmailApp",
            targets: ["EmailApp"]),
    ],
    dependencies: [
        // Google Sign-In SDK
        .package(url: "https://github.com/google/GoogleSignIn-Swift", from: "7.0.0"),
    ],
    targets: [
        .target(
            name: "EmailApp",
            dependencies: [
                .product(name: "GoogleSignIn", package: "GoogleSignIn-Swift"),
            ]),
    ]
)


