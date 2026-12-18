// Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
// SPDX-License-Identifier: Apache-2.0

// E2E tests for the tracking SDK against the live service, using only its
// public API, the way the README does: create a LocationTracker from an
// identity pool and a tracker name, then read the device's position history.
// Uploading positions needs CoreLocation updates, which a CI runner can't
// grant, so that path is covered by the repo's own integration tests.
//
// The tests read their configuration from the environment (see
// scripts/run-e2e.sh) and fail when a value is missing.

import AmazonLocationiOSTrackingSDK
import XCTest

final class TrackingSdkE2ETests: XCTestCase {
    private struct MissingEnv: Error, CustomStringConvertible {
        let name: String
        var description: String { "\(name) env var must be provided" }
    }

    private func env(_ name: String) throws -> String {
        guard let value = ProcessInfo.processInfo.environment[name], !value.isEmpty else {
            throw MissingEnv(name: name)
        }
        return value
    }

    private func makeTracker() async throws -> LocationTracker {
        try await LocationTracker(identityPoolId: env("IDENTITY_POOL_ID"), trackerName: env("TRACKER_NAME"))
    }

    func testLocationTrackerSignsInWithIdentityPool() async throws {
        let tracker = try await makeTracker()

        XCTAssertNotNil(tracker.getDeviceId(), "expected the tracker to have a device ID")
    }

    func testGetTrackerDeviceLocation() async throws {
        let tracker = try await makeTracker()

        // A device with no uploads has an empty history, so a successful,
        // signed response is the check: an unauthorized request throws.
        let output = try await tracker.getTrackerDeviceLocation(nextToken: nil, maxResults: 10)

        XCTAssertNotNil(output.devicePositions, "expected GetDevicePositionHistory to return a positions list")
    }
}
