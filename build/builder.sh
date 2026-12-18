#!/usr/bin/env bash
# Copyright 2026 The osvbng Authors
# SPDX-License-Identifier: GPL-2.0-or-later

# Shared plumbing for the build container, sourced by build.sh: the
# image, the volumes and the container's name, as osvbng-vpp's
# build/builder.sh does for VPP.

TAG="${FRR_TAG:-frr-10.7.1}"
# The base distribution is part of every name: a tree or a ccache made
# on one base is never reused on another.
BASE=debian13
IMG="osvbng-frr-builder:${TAG}-${BASE}"
WORK_VOL=osvbng-frr-work-${BASE}
CCACHE_VOL=osvbng-frr-ccache-${BASE}

# The osvbng part of the debs' version: when the build's inputs last
# changed (the patch queue, the build itself) and at which commit, in
# UTC so it sorts. Two builds of the same inputs carry the same
# version, and dpkg sees a changed build as newer. Empty outside a git
# checkout, where inner-build.sh leaves FRR's version as it is.
build_revision() {
  TZ=UTC git log -1 --date=format-local:%Y%m%d%H%M --format=%cd.%h -- patches build 2>/dev/null || true
}

ensure_builder() {
  if ! docker image inspect "$IMG" >/dev/null 2>&1; then
    docker build -t "$IMG" --build-arg FRR_TAG="$TAG" \
      -f build/Dockerfile.builder build
  fi
  docker volume create "$WORK_VOL" >/dev/null
  docker volume create "$CCACHE_VOL" >/dev/null
}

BUILD_NAME=osvbng-frr-build

run_build() {
  # The trap removes by id, after the name is ours: removing by name
  # after a refused create would stop the build that holds it.
  if ! BUILD_ID=$(docker create --rm --name "$BUILD_NAME" "$@"); then
    echo "an FRR build may already be running on $WORK_VOL (container $BUILD_NAME)" >&2
    exit 1
  fi
  trap 'docker rm -f "$BUILD_ID" >/dev/null 2>&1 || true' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  docker start -a "$BUILD_ID" &
  wait $!
}
