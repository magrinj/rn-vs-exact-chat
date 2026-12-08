#!/bin/sh
# Release build -> install -> launch on the physical iPhone.
set -e
cd "$(dirname "$0")/.."
DEVICE=${DEVICE:?set DEVICE to the iPhone UDID (xcrun devicectl list devices)}
flutter build ios --release
xcrun devicectl device install app --device "$DEVICE" build/ios/iphoneos/Runner.app
xcrun devicectl device process launch --terminate-existing --device "$DEVICE" com.magrinj.flutterApp
