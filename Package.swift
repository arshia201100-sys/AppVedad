// swift-tools-version: 5.8
import PackageDescription

let package = Package(
    name: "VedadTeamApp",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "VedadTeamApp", targets: ["VedadTeamApp"]),
    ],
    dependencies: [
        .package(url: "https://github.com/socketio/socket.io-client-swift.git", from: "16.0.0"),
    ],
    targets: [
        .target(
            name: "VedadTeamApp",
            dependencies: [
                .product(name: "SocketIO", package: "socket.io-client-swift"),
            ],
            path: ".",
            exclude: [
                "backend",
                ".github",
                "build",
                "project.yml",
                "README.md",
            ]
        ),
    ]
)
