#!/usr/bin/env bash
# Copyright 2026 The osvbng Authors
# SPDX-License-Identifier: GPL-2.0-or-later

# The release build: the pinned FRR tag, the patch queue, the build
# options in config.site, debs into dist/. The only path that produces
# artifacts.

set -euo pipefail
cd "$(dirname "$0")/.."
source build/builder.sh

ensure_builder
mkdir -p dist

run_build \
  -e FRR_TAG="$TAG" \
  -e OSVBNG_REVISION="$(build_revision)" \
  -v "$WORK_VOL":/work \
  -v "$CCACHE_VOL":/ccache \
  -v "$PWD/patches":/patches:ro \
  -v "$PWD/dist":/out \
  -v "$PWD/build/config.site":/config.site:ro \
  -v "$PWD/build/inner-build.sh":/inner-build.sh:ro \
  "$IMG" bash /inner-build.sh
