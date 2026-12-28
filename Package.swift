// swift-tools-version: 6.0
//
//  Package.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import PackageDescription

let package = Package(
    name: "UnveilKit",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "UnveilKit", targets: ["UnveilKit"])
    ],
    targets: [
        .target(name: "UnveilKit", resources: [.process("Peel/Shaders"), .process("Ripple/Shaders")]),
        .testTarget(name: "UnveilKitTests", dependencies: ["UnveilKit"])
    ],
    swiftLanguageModes: [.v6]
)
