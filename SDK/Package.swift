// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "MKBeaconXTag",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "MKBeaconXTag", targets: ["MKBeaconXTag"])
    ],
    dependencies: [
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3")
    ],
    targets: [
        .target(
            name: "MKBeaconXTag",
            dependencies: [
                .product(name: "MKSwiftBleModule", package: "MKSwiftBleModule")
            ],
            swiftSettings: [.define("DEBUG", .when(configuration: .debug))],
            linkerSettings: [.linkedFramework("CoreBluetooth")]
        )
    ]
)
