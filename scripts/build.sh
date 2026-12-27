#!/usr/bin/env bash
# Builds system.img and vendor.img from a tree prepared by sync.sh.
#
#   build.sh VERSION DIR PRODUCT OUTPUT_DIR
#   PRODUCT is waydroid_arm64 or waydroid_arm64_only
set -euo pipefail

version=$1 top=$2 product=$3 output=$4
# shellcheck source=scripts/versions.sh
source "$(dirname "${BASH_SOURCE[0]}")/versions.sh"
load_version "$version"

# These images are published, so keep Google apps out of them.
export ANDROID_USE_GAPPS=false

export USE_CCACHE=1 CCACHE_EXEC=/usr/bin/ccache
export CCACHE_DIR=${CCACHE_DIR:-$top/../ccache}
ccache -M 50G

mkdir -p "$output"
output=$(realpath "$output")
cd "$top"

set +eu   # Android's build scripts do not run under strict mode
# shellcheck source=/dev/null
source build/envsetup.sh
lunch "lineage_${product}${RELEASE_CONFIG:+-$RELEASE_CONFIG}-userdebug" || exit 1
m systemimage vendorimage || exit 1
set -eu

out=out/target/product/$product
if find "$out/system" -iname '*GmsCore*.apk' -o -iname 'Phonesky.apk' | grep .; then
  echo "Google apps ended up in the image, refusing to package it" >&2
  exit 1
fi

name=lineage-${LINEAGE_BRANCH#lineage-}-$(date -u +%Y%m%d)-VANILLA-$product
for image in system vendor; do
  file "$out/$image.img"
  zip -j "$output/$name-$image.zip" "$out/$image.img"
done
repo manifest -r -o "$output/$name-manifest.xml"
(cd "$output" && sha256sum -- *.zip > "$name-SHA256SUMS")
