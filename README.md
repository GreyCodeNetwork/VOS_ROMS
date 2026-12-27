# VOS ROMs

GitHub Actions workflows that build LineageOS images for [Waydroid](https://waydro.id) on ARM64.

| Android | LineageOS | Waydroid source | Status |
|---|---|---|---|
| 13 | 20.0 | [waydroid, `lineage-20`](https://github.com/waydroid/android_vendor_waydroid/tree/lineage-20) | Official stable branch |
| 16 | 23.2 | [waydroid, `dev/lineage-23.2`](https://github.com/waydroid/android_vendor_waydroid/tree/dev/lineage-23.2) | Official development branch |
| 17 | 24.0 | [WayDroid-ATV, `lineage-24.0`](https://github.com/WayDroid-ATV/android_vendor_waydroid/tree/lineage-24.0) | Community port, experimental on ARM64 |

The images are vanilla, without Google apps. Sources are set in [`scripts/versions.sh`](scripts/versions.sh).

## Workflows

- **Check sources** runs on GitHub's free runners. It checks that the manifests are valid and the Waydroid patches apply. It does not compile.
- **Build Waydroid ARM64** does the full build and publishes the images as a release. Start it from the Actions tab.

## Your own changes

Put patches in `patches/<android version>/<project path>/`, such as `patches/17/packages/apps/SetupWizard/0001-example.patch`, made with `git format-patch`. They are applied together with Waydroid's patches in file name order. A patch with the same path and name as one of Waydroid's replaces it.

## Build machine

A full build does not fit GitHub's free runners (4 CPUs, 16 GB of RAM, 14 GB of guaranteed disk, 6 hours per job), so it runs on a self-hosted runner:

- x86-64 Linux with Docker. The ARM64 images are cross-compiled.
- 64 GB of RAM recommended, 32 GB including swap at minimum.
- 400 GB of free SSD space recommended, 300 GB at minimum.

Setup:

1. Add the machine under **Settings > Actions > Runners > New self-hosted runner**. The user that runs it must be able to use Docker.
2. Builds are stored in `/srv/vos-build`. To change that, set a repository variable named `BUILD_DIR`.
3. To use other runner labels, set a repository variable named `BUILD_RUNNER` to a JSON list, such as `["my-builder"]`.

**Security:** this repository is public, and a pull request from a fork can try to run code on a self-hosted runner. Make the repository private, or set **Settings > Actions > General > Approval for running fork pull request workflows** to require approval for all external contributors.

## Install the images

Download the `system` and `vendor` zips of one release, then on the ARM64 device:

```sh
sudo mkdir -p /etc/waydroid-extra/images
sudo unzip -o '*-system.zip' -d /etc/waydroid-extra/images
sudo unzip -o '*-vendor.zip' -d /etc/waydroid-extra/images
sudo waydroid init -f
```

When you change to another Android version, start with clean data. This deletes all apps and files in Waydroid:

```sh
sudo rm -rf ~/.local/share/waydroid /var/lib/waydroid/overlay*
```
