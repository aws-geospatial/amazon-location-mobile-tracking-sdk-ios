#!/usr/bin/env bash
# Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
# SPDX-License-Identifier: Apache-2.0
#
# Runs the e2e tests in e2e/, a consumer Swift package that depends on the
# tracking SDK the way an app does, against the live service.
#
# Usage: scripts/run-e2e.sh [version] [swift test options...]
#   version is "local" (default) to test the SDK in this checkout, "latest" to
#   test the newest released tag, or a released tag such as 1.1.0. Further
#   arguments go to `xcodebuild test`, e.g.
#   -only-testing:TrackingSdkE2ETests/TrackingSdkE2ETests/testGetTrackerDeviceLocation.
#
# The SDK's sources only build with xcodebuild (its Core Data model needs
# Xcode's build tools), so this runs xcodebuild rather than `swift test`.
#
# Needs IDENTITY_POOL_ID and TRACKER_NAME.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="${1:-local}"
shift || true

case "$VERSION" in
  local)
    unset TRACKING_SDK_VERSION
    echo "Testing the tracking SDK in this checkout"
    ;;
  latest)
    TRACKING_SDK_VERSION="$(git ls-remote --tags --refs https://github.com/aws-geospatial/amazon-location-mobile-tracking-sdk-ios.git |
      sed 's#.*refs/tags/##' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1)"
    export TRACKING_SDK_VERSION
    echo "Testing the latest released tag, $TRACKING_SDK_VERSION"
    ;;
  *)
    export TRACKING_SDK_VERSION="$VERSION"
    echo "Testing the released tag $TRACKING_SDK_VERSION"
    ;;
esac

# xcodebuild passes TEST_RUNNER_<NAME> variables to the tests as <NAME>.
export TEST_RUNNER_IDENTITY_POOL_ID="${IDENTITY_POOL_ID:-}"
export TEST_RUNNER_TRACKER_NAME="${TRACKER_NAME:-}"

cd "$REPO_ROOT/e2e"
xcodebuild test \
  -scheme TrackingSdkE2E-Package \
  -destination 'platform=macOS' \
  -skipPackagePluginValidation \
  "$@"
