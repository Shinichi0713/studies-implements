// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TodoApp",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .executable(name: "TodoApp", targets: ["TodoApp"]),
    ],
    targets: [
        .executableTarget(
            name: "TodoApp",
            path: "Sources"
        ),
    ]
)
