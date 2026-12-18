// swift-tools-version: 5.8

// Consumer package for the e2e tests. It depends on the tracking SDK the way
// an app does, so the tests exercise the SDK as customers get it:
//
//   - TRACKING_SDK_VERSION unset: the SDK in the parent folder (this commit).
//   - TRACKING_SDK_VERSION=<x.y.z>: that released tag from GitHub, for the
//     post-release check and the daily canary.

import Foundation
import PackageDescription

let sdkVersion = ProcessInfo.processInfo.environment["TRACKING_SDK_VERSION"].flatMap { $0.isEmpty ? nil : $0 }
let trackingSdk: Package.Dependency = sdkVersion.map {
    .package(url: "https://github.com/aws-geospatial/amazon-location-mobile-tracking-sdk-ios.git", exact: Version($0)!)
} ?? .package(name: "AmazonLocationiOSTrackingSDK", path: "..")

let package = Package(
    name: "TrackingSdkE2E",
    platforms: [.macOS(.v12)],
    dependencies: [trackingSdk],
    targets: [
        .testTarget(
            name: "TrackingSdkE2ETests",
            dependencies: [
                .product(
                    name: "AmazonLocationiOSTrackingSDK",
                    package: sdkVersion == nil ? "AmazonLocationiOSTrackingSDK" : "amazon-location-mobile-tracking-sdk-ios"
                ),
            ]
        ),
    ]
)
