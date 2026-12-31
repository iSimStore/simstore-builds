#!/bin/bash
set -euo pipefail
app_dir=$(cd "$(dirname "$0")" && pwd)
source "$app_dir/../../scripts/build-common.sh"
setup_python
xcode_version=$(xcodebuild -version | awk '/^Xcode / {print $2}')
[[ $(printf '%s\n' "$MIN_XCODE_VERSION" "$xcode_version" | sort -V | head -1) == "$MIN_XCODE_VERSION" ]] || {
  echo "Requires Xcode $MIN_XCODE_VERSION or later." >&2
  exit 1
}
checkout_patched "$(manifest_field source.repository)" "$(manifest_field source.revision)" \
  "$work/source" "$app_dir/patches/ios-simulator.patch"

font_license="$work/SourceHanSans-LICENSE.txt"
if [[ ! -f "$font_license" ]]; then
  curl -fsSL --retry 3 https://raw.githubusercontent.com/adobe-fonts/source-han-sans/2.004R/LICENSE.txt \
    -o "$font_license.partial"
  mv "$font_license.partial" "$font_license"
fi
echo "$FONT_LICENSE_SHA256  $font_license" | shasum -a 256 -c -
