#!/bin/bash
# build.sh mac       -> builds LocalAgent.app and puts it in ~/Applications
# build.sh sim [ID]  -> builds for the booted iOS simulator (or device ID) and starts it
set -euo pipefail
cd "$(dirname "$0")"
out="$PWD/build"
if [ "${1:-mac}" = mac ]; then
  xcodebuild -quiet -project LocalAgent.xcodeproj -target LocalAgent -sdk macosx SYMROOT="$out" OBJROOT="$out/obj" ARCHS=arm64 build
  mkdir -p ~/Applications
  rm -rf ~/Applications/LocalAgent.app
  mv "$out/Release/LocalAgent.app" ~/Applications/LocalAgent.app  # one copy only, or macOS may open the stale one
  echo "installed: ~/Applications/LocalAgent.app"
else
  xcodebuild -quiet -project LocalAgent.xcodeproj -target LocalAgent -sdk iphonesimulator SYMROOT="$out" OBJROOT="$out/obj" ARCHS=arm64 build
  xcrun simctl install "${2:-booted}" "$out/Release-iphonesimulator/LocalAgent.app"
  xcrun simctl launch "${2:-booted}" local.agent.app
fi
