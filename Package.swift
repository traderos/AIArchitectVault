// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TheAIArchitectVault",
    platforms: [
        .iOS(.v17),
    ],
    products: [
        .executable(name: "TheAIArchitectVault", targets: ["TheAIArchitectVault"]),
    ],
    dependencies: [
        .package(url: "https://github.com/firebase/firebase-ios-sdk", from: "11.6.0"),
        .package(url: "https://github.com/google/GoogleSignIn-iOS", from: "8.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "TheAIArchitectVault",
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseCore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestoreSwift", package: "firebase-ios-sdk"),
                .product(name: "GoogleSignIn", package: "GoogleSignIn-iOS"),
            ],
            path: "Sources/TheAIArchitectVault",
            resources: [
                .process("Resources"),
            ]
        ),
    ]
)
