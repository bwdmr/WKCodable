// swift-tools-version:6.3
import PackageDescription

var package = Package(
    name: "WKCodable",
    platforms: [
      .macOS(.v15),
    ],
    products: [
        .library(name: "WKCodable", targets: ["WKCodable"]),
    ],
    targets: [
        .target(name: "WKCodable"),
        .testTarget(
            name: "WKCodableTests",
            dependencies: ["WKCodable"]),
    ]
)
