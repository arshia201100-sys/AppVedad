// swift-tools-version: 5.8
import PackageDescription

let package = Package(
    name: "VedadTeamApp",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "VedadTeamApp", targets: ["VedadTeamApp"]),
    ],
    dependencies: [
        // Socket.IO client for real-time chat (compatible with Node.js Socket.io server)
        .package(url: "https://github.com/socketio/socket.io-client-swift.git", from: "1.6.0"),
    ],
    targets: [
        .target(
            name: "VedadTeamApp",
            dependencies: [
                .product(name: "SocketIO", package: "socket.io-client-swift"),
            ],
            path: ".",
            exclude: ["backend", ".github"]),
    ]
)
