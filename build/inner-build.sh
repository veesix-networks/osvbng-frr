#!/bin/bash
# Copyright 2026 The osvbng Authors
# SPDX-License-Identifier: GPL-2.0-or-later

# Runs INSIDE the builder container: fetch the pin, apply the patch
# queue in order, build FRR's own Debian packaging with the options of
# /config.site, and put the debs in /out. The tree is cleaned before
# every build; ccache keeps that from being slow.

set -euo pipefail

TAG="${FRR_TAG:-frr-10.7.1}"
cd /work

if [ ! -d frr/.git ]; then
  git clone https://github.com/FRRouting/frr.git frr
fi
cd frr
# A release tag of FRR's never moves, so a tree that has it needs
# nothing from the network.
if ! git rev-parse -q --verify "refs/tags/$TAG" >/dev/null; then
  git fetch --tags --force origin
fi
git checkout -f "$TAG"
git clean -fdx

shopt -s nullglob
patches=(/patches/*.patch)
if [ ${#patches[@]} -gt 0 ]; then
  for p in "${patches[@]}"; do
    echo "applying $(basename "$p")"
    git apply --verbose "$p"
  done
else
  echo "patch queue empty"
fi

# FRR versions its debs from debian/changelog ("10.7.1-0") whatever
# went into the build, so dpkg could not tell osvbng's build from the
# FRR project's. The build's revision is appended, which also sorts it
# above the project's own "10.7.1-0~deb13u1".
if [ -n "${OSVBNG_REVISION:-}" ]; then
  version="$(dpkg-parsechangelog -S Version)+osvbng${OSVBNG_REVISION}"
  dch --maintmaint -b -v "$version" "osvbng build: the options of build/config.site and the patch queue."
fi

export PATH="/usr/lib/ccache:$PATH"
export CONFIG_SITE=/config.site
# FRR's own unit tests run in FRR's CI on the tag; the FRR this builds
# is proven by osvbng's lab suites.
export DEB_BUILD_OPTIONS="nocheck parallel=$(nproc)"
rm -f /work/*.deb /work/*.buildinfo /work/*.changes
dpkg-buildpackage -b -uc -us

# Every option of config.site must have reached configure; a build
# that silently lost one is no build of ours.
grep -q '^#define SUPPORT_REALMS 1' build/config.h || {
  echo "the build has no realm support: CONFIG_SITE was not read" >&2
  exit 1
}

mkdir -p /out
rm -f /out/*.deb
cp /work/*.deb /out/
echo "== artifacts:"
ls -la /out/
ccache -s | head -6 || true
