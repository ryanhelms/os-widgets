// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "AIAccountsCore",
    platforms: [.macOS(.v14)],
    products: [.library(name: "AIAccountsCore", targets: ["AIAccountsCore"])],
    targets: [
        .target(name: "AIAccountsCore"),
        .testTarget(name: "AIAccountsCoreTests", dependencies: ["AIAccountsCore"]),
    ]
)
