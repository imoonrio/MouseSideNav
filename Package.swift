// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MouseSideNav",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "MouseSideNav", targets: ["MouseSideNav"]),
        .library(name: "MouseSideNavCore", targets: ["MouseSideNavCore"])
    ],
    targets: [
        .executableTarget(
            name: "MouseSideNav",
            dependencies: ["MouseSideNavCore"],
            resources: [
                .process("Resources")
            ]
        ),
        .target(name: "MouseSideNavCore"),
        .testTarget(
            name: "MouseSideNavCoreTests",
            dependencies: ["MouseSideNavCore"]
        )
    ]
)
