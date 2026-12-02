// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "s2j-maintenance-store",
    defaultLocalization: "en",
    platforms: [
        .macOS("15.0")
    ],
    products: [
        .library(
            name: "S2JMaintenanceStore",
            targets: ["S2JMaintenanceStore"]
        )
    ],
    targets: [
        .target(
            name: "S2JMaintenanceStore",
            dependencies: []
        ),
        .testTarget(
            name: "S2JMaintenanceStoreTests",
            dependencies: ["S2JMaintenanceStore"]
        )
    ]
)
