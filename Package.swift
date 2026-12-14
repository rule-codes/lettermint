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
        .library(name: "Lettermint", targets: ["Lettermint"]),
        .library(name: "Lettermint HTTP Client", targets: ["Lettermint HTTP Client"]),
        .library(name: "Lettermint Sender", targets: ["Lettermint Sender"]),
        .library(name: "Lettermint Test Support", targets: ["Lettermint Test Support"]),
    ],
    traits: [
        .trait(name: "HTTPClient", description: "Lettermint HTTP Client: the origin and the token header over http-client"),
        .trait(name: "Email", description: "Lettermint Sender: an Email.Sender of email over the interface", enabledTraits: ["HTTPClient"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main", traits: ["Interface", "JSON"]),
        .package(
            url: "https://github.com/rule-codes/http-client",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["HTTPClient"]))]
        ),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros"]),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Macros", "Syntax"]),
        .package(url: "https://github.com/rule-codes/email", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
    ],
    targets: [
        .target(
            name: "Lettermint",
            dependencies: [
                .product(name: "Interface", package: "interface"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Router JSON", package: "http-router"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Lettermint HTTP Client",
            dependencies: [
                .target(name: "Lettermint"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "HTTP Client Interface", package: "http-client"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Lettermint Sender",
            dependencies: [
                .target(name: "Lettermint"),
                .target(name: "Lettermint HTTP Client"),
                .product(name: "Email Sending", package: "email"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Email", package: "email"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "HTTP Client Interface", package: "http-client"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Lettermint Test Support",
            dependencies: [
                .target(name: "Lettermint"),
                .product(name: "Interface Test Support", package: "interface"),
            ]
        ),
        .testTarget(
            name: "Lettermint Tests",
            dependencies: [
                .target(name: "Lettermint"),
                .target(name: "Lettermint HTTP Client"),
                .target(name: "Lettermint Test Support"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Interface Test Support", package: "interface"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "HTTP Client Interface", package: "http-client"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .testTarget(
            name: "Lettermint Sender Tests",
            dependencies: [
                .target(name: "Lettermint Sender"),
                .product(name: "Email", package: "email"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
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
