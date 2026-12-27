#!/usr/bin/env bash
# Installs the Android build tools in the Ubuntu 22.04 job container.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get update -q
apt-get install -yq --no-install-recommends \
  bc bison build-essential ca-certificates ccache cpio curl file flex fontconfig \
  g++-multilib gcc-multilib git git-lfs glslang-tools gnupg gperf imagemagick kmod \
  lib32ncurses-dev lib32readline-dev lib32z1-dev libelf-dev liblz4-tool \
  libncurses5 libncurses5-dev libssl-dev libtinfo5 libxml2 libxml2-utils lz4 lzop \
  ninja-build openssl pkg-config pngcrush procps python3 python3-mako \
  python3-packaging python3-pip python3-pycparser python3-setuptools python3-yaml \
  rsync squashfs-tools unzip wget xsltproc xxd zip zlib1g-dev zstd

# Mesa needs Meson 1.4 or newer, Ubuntu 22.04 ships 0.61.
pip3 install -q meson==1.7.2

curl -fsSL --retry 5 https://storage.googleapis.com/git-repo-downloads/repo -o /usr/local/bin/repo
chmod +x /usr/local/bin/repo

git lfs install --system
git config --global user.name "VOS ROM builder"
git config --global user.email "builder@localhost"
git config --global color.ui false
git config --global --add safe.directory '*'
