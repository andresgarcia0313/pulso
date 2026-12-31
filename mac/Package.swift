// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Pulso",
    defaultLocalization: "es",
    platforms: [.macOS(.v15)],
    targets: [
        .target(name: "CSensorHid", linkerSettings: [.linkedFramework("IOKit")]),
        .target(name: "Nucleo"),
        .target(name: "Sensores", dependencies: ["Nucleo", "CSensorHid"]),
        .target(name: "Mcp"),
        .executableTarget(name: "Pulso", dependencies: ["Nucleo", "Sensores", "Mcp"]),
        .testTarget(name: "NucleoTests", dependencies: ["Nucleo"]),
        .testTarget(name: "SensoresTests", dependencies: ["Sensores"]),
        .testTarget(name: "McpTests", dependencies: ["Mcp"]),
        .testTarget(name: "PulsoTests", dependencies: ["Pulso"]),
    ]
)
