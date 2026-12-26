# osvbng-frr

The FRR that osvbng's user planes run: FRR's own Debian packaging at a
pinned release, built with the options osvbng needs and the patch
queue in `patches/` applied in order. Consumed by
veesix-networks/osvbng, whose container image, host packages and VM
image install these debs in place of the FRR project's package.

Licensed under the GNU General Public License v2.0 or later, as FRR is.
Every patch here is offered to FRR, and one FRR accepts is dropped at
the pin that brings it in.

The decision and its reasons are osvbng's ADR 0117 (osvbng-context).

## Build

- Pin: FRR `frr-10.7.1` (`FRR_TAG` in `build/builder.sh`). A new point
  release of the pinned line is taken as soon as it is published; a
  new major line is a pull request that rebases the patch queue and
  lists the disposition of every patch.
- Options: `build/config.site`, read by FRR's configure through
  `CONFIG_SITE`, so FRR's `debian/rules` is used unchanged. Today it
  turns on realms (`--enable-realms`): a kernel route's realm is read
  as its route tag.
- Patch format: `patches/NNNN-short-name.patch`, applied in lexical
  order with `git apply`. Every patch carries a header block:

```
Problem: <one sentence, what breaks without this>
Upstream: <pull request link, or "not submitted" with why>
Upstream-Status: submitted | merged-in-<version> | local-only
```

- Upstream first: a patch FRR can take goes to FRR; local-only needs a
  stated reason. One patch today: watchfrr restarts a daemon at its death
  and not at its next poll (osvbng ADR 0140).
- `make frr-build`: the release build. A builder image with FRR's
  build dependencies at the pinned tag, persistent source and ccache
  volumes, the tree cleaned, the queue applied, `dpkg-buildpackage`,
  debs into `dist/`, versioned `<FRR's version>+osvbng<revision>` so
  they sort above the FRR project's own. Runs on the build host, never
  in CI. The build fails if an option of `config.site` did not reach
  configure.
- `make check`: what CI runs. Headers, patch headers and style; no FRR
  build.

## Layout

```
build/     builder image, release build, config.site
patches/   FRR patch queue
scripts/   repo checks
dist/      release debs (untracked)
```
