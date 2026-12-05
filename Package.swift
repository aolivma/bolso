// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Bolso",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "BolsoCore", targets: ["BolsoCore"])
    ],
    targets: [
        .target(
            name: "BolsoCore",
            path: "Sources/BolsoCore"
        )
    ],
    swiftLanguageModes: [.v5]
)
