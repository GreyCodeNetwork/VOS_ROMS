#!/usr/bin/env bash
# Downloads the source for one Android version and applies the Waydroid patches.
#
#   sync.sh VERSION DIR            full source tree, ready to build
#   sync.sh VERSION DIR --check    only the projects that get patched
set -euo pipefail

version=$1 top=$2 mode=${3:-}
# shellcheck source=scripts/versions.sh
source "$(dirname "${BASH_SOURCE[0]}")/versions.sh"
load_version "$version"

export TERM=${TERM:-xterm}   # the Waydroid scripts call tput
jobs=$(nproc); (( jobs > 8 )) && jobs=8

sync() {
  local try
  for try in 1 2 3; do
    repo sync -c -d -j"$jobs" --force-sync --no-tags --no-clone-bundle "$@" && return
    echo "repo sync failed (attempt $try of 3)" >&2
    sleep 30
  done
  return 1
}

mkdir -p "$top"
cd "$top"

rm -rf .repo/local_manifests
repo init -q -u https://github.com/LineageOS/android.git -b "$LINEAGE_BRANCH" \
  --depth=1 --git-lfs --no-clone-bundle </dev/null
sync build/make

# Run Waydroid's generator from a checkout so it uses that branch's own manifests.
rm -rf .waydroid-vendor
git clone -q --depth 1 -b "$VENDOR_REF" "https://github.com/$VENDOR_REPO" .waydroid-vendor
bash .waydroid-vendor/manifest_scripts/generate-manifest.sh
repo manifest -o /dev/null   # fails here if the combined manifest is not valid

if [[ $mode == --check ]]; then
  sdk=$(sed -n 's/^sdkv=\([0-9]*\)$/\1/p' .waydroid-vendor/waydroid-patches/apply-patches.sh)
  if [[ -z $sdk ]]; then
    sdk=$(sed -n 's/.*PLATFORM_SDK_VERSION := \([0-9]*\).*/\1/p' build/make/core/version_defaults.mk)
  fi
  mapfile -t projects < <(cd ".waydroid-vendor/waydroid-patches/base-patches-$sdk" &&
    find . -name '*.patch' -printf '%P\n' | xargs -n1 dirname | sort -u)
  (( ${#projects[@]} )) || { echo "No patches found for SDK $sdk" >&2; exit 1; }
  sync vendor/extra device/waydroid/waydroid "${projects[@]}"
else
  sync
fi

vendor/extra/waydroid-patches/apply-patches.sh
