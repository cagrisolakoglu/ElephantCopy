// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "ElephantCopy",
    targets: [
        .target(name: "ElephantCore"),
        .executableTarget(name: "ElephantCopy", dependencies: ["ElephantCore"]),
        .executableTarget(name: "ElephantSelfTest", dependencies: ["ElephantCore"]),
    ]
)
