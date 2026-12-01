// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "lettermint",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Lettermint Sender", targets: ["Lettermint Sender"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/lettermint-co-api", branch: "main"),
        .package(url: "https://github.com/rule-codes/email", branch: "main"),
        .package(url: "https://github.com/rule-codes/email-standard", branch: "main"),
        .package(url: "https://github.com/rule-codes/emailaddress-standard", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-client", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
    ],
    targets: [
        .target(
            name: "Lettermint Sender",
            dependencies: [
                .product(name: "Lettermint", package: "lettermint-co-api"),
                .product(name: "Email Sending", package: "email"),
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "EmailAddress Standard", package: "emailaddress-standard"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "Byte", package: "byte"),
                .product(name: "RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .testTarget(
            name: "Lettermint Sender Tests",
            dependencies: [
                .target(name: "Lettermint Sender"),
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "EmailAddress Standard", package: "emailaddress-standard"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "Byte", package: "byte"),
                .product(name: "RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
