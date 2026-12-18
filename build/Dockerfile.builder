# Copyright 2026 The osvbng Authors
# SPDX-License-Identifier: GPL-2.0-or-later

# The FRR builder: Debian 13, the base the user plane and the host
# packages run on, with FRR's own build dependencies at the pinned tag
# installed from its debian/control, so a build never runs apt.

FROM debian:13
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    git ca-certificates build-essential devscripts equivs ccache \
    && rm -rf /var/lib/apt/lists/*

ARG FRR_TAG=frr-10.7.1
RUN git clone --depth 1 --branch ${FRR_TAG} https://github.com/FRRouting/frr.git /tmp/frr \
    && cd /tmp/frr \
    && apt-get update \
    && mk-build-deps -i -r -t "apt-get -y --no-install-recommends" debian/control \
    && rm -rf /tmp/frr /var/lib/apt/lists/*

ENV CCACHE_DIR=/ccache
WORKDIR /work
