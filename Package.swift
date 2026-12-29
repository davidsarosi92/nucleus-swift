// swift-tools-version:5.9
// SPDX-FileCopyrightText: 2026 Dávid Sárosi
// SPDX-License-Identifier: MIT

// The Swift driver for nucleus (drivers/swift): `Nucleus` connects to a
// server; `NucleusEmbedded` opens a database inside the app — the engine
// as a static library in NucleusEmbedded.xcframework, which
// build-xcframework.sh makes (PLAN.md §M14.23).  Without it the package
// has the driver alone.
import Foundation
import PackageDescription

let here = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let embedded = true

var products: [Product] = [.library(name: "Nucleus", targets: ["Nucleus"])]
var targets: [Target] = [
    // The C driver (drivers/c), compiled as it is.
    .target(name: "CNucleus"),
    .target(name: "Nucleus", dependencies: ["CNucleus"]),
    .testTarget(name: "NucleusTests", dependencies: ["Nucleus"]),
]
if embedded {
    products.append(.library(name: "NucleusEmbedded", targets: ["NucleusEmbedded"]))
    targets += [
        .binaryTarget(name: "NucleusEmbeddedBinary", url: "https://github.com/davidsarosi92/nucleus/releases/download/v0.5.2/NucleusEmbedded-0.2.2.xcframework.zip", checksum: "15d680a54410c03790255a23dca35418fb5e84df96da8e5f495f7a042d32d903"),
        // nc_connect_io over the engine's nce_send / nce_recv.
        .target(name: "CNucleusEmbedded", dependencies: ["CNucleus", "NucleusEmbeddedBinary"]),
        .target(name: "NucleusEmbedded", dependencies: ["Nucleus", "CNucleusEmbedded", "NucleusEmbeddedBinary"]),
        .testTarget(name: "NucleusEmbeddedTests", dependencies: ["NucleusEmbedded"]),
    ]
}

let package = Package(
    name: "Nucleus",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: products,
    targets: targets,
    cLanguageStandard: .c99
)
