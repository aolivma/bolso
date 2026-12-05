// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Bolso",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "Bolso", targets: ["Bolso"]),
        .library(name: "BolsoCore", targets: ["BolsoCore"])
    ],
    targets: [
        .target(
            name: "BolsoCore",
            path: "Sources/BolsoCore"
        ),
        .executableTarget(
            name: "Bolso",
            dependencies: ["BolsoCore"],
            path: "Sources/Bolso"
        ),
        .executableTarget(
            name: "BolsoSelfTest",
            dependencies: ["BolsoCore"],
            path: "Sources/BolsoSelfTest"
        )
    ],
    swiftLanguageModes: [.v5]
)
