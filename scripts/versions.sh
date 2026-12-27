# shellcheck shell=bash disable=SC2034
# Where each Android version's source comes from. Sourced by the other scripts.
#
#   LINEAGE_BRANCH    branch of LineageOS/android
#   VENDOR_REPO/REF   Waydroid patches and manifests
#   RELEASE_CONFIG    middle part of the lunch target (Android 14 and later)

load_version() {
  case "$1" in
    13) # Official Waydroid branch
      LINEAGE_BRANCH=lineage-20.0
      VENDOR_REPO=waydroid/android_vendor_waydroid
      VENDOR_REF=lineage-20
      RELEASE_CONFIG= ;;
    16) # Official Waydroid development branch
      LINEAGE_BRANCH=lineage-23.2
      VENDOR_REPO=waydroid/android_vendor_waydroid
      VENDOR_REF=dev/lineage-23.2
      RELEASE_CONFIG=bp4a ;;
    17) # Community port, there is no official Waydroid branch yet
      LINEAGE_BRANCH=lineage-24.0
      VENDOR_REPO=WayDroid-ATV/android_vendor_waydroid
      VENDOR_REF=lineage-24.0
      RELEASE_CONFIG=cp2a ;;
    *) echo "Unsupported Android version: $1 (use 13, 16 or 17)" >&2; return 1 ;;
  esac
}
