# Copyright 2026 The osvbng Authors
# SPDX-License-Identifier: GPL-2.0-or-later

.PHONY: frr-build check

# Release: clean tree, patch queue, the options of build/config.site,
# debs into dist/. Runs on the build host, never in CI.
frr-build:
	./build/build.sh

# What CI runs: headers, patch headers and style; no FRR build.
check:
	./scripts/check-repo.sh
