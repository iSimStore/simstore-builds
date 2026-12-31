#!/bin/bash
set -euo pipefail
app_dir=$(cd "$(dirname "$0")" && pwd)
source "$app_dir/../../scripts/build-common.sh"
start_build "$@"
cd "$work/source"
xcodebuild -project Chinendar.xcodeproj -scheme 'Chinendar iOS' -configuration Release \
  -derivedDataPath "$work/derived-data" \
  -clonedSourcePackagesDirPath "$work/swift-packages" -packageCachePath "$work/swift-package-cache" \
  -onlyUsePackageVersionsFromResolvedFile "${simulator_settings[@]}" \
  CODE_SIGN_STYLE=Manual PROVISIONING_PROFILE_SPECIFIER= \
  build 2>&1 | tee "$work/logs/xcode-release.log"
python3 "$repo_dir/scripts/check_patch.py" "$work/source" "$app_dir/patches/ios-simulator.patch"

app="$work/derived-data/Build/Products/Release-iphonesimulator/Chinendar.app"
cp LICENSE.txt "$app/Chinendar-LICENSE.txt"
install -m 644 "$work/swift-packages/checkouts/CelestialSystem/LICENSE" "$app/CelestialSystem-LICENSE.txt"
cp "$work/SourceHanSans-LICENSE.txt" "$app/"
finish_build "$app" Chinendar.app
