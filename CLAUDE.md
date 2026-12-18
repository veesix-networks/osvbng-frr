# osvbng-frr - working notes for Claude

The FRR osvbng's user planes run, built from a pinned FRR release with
the options in `build/config.site` and the patch queue in `patches/`
(osvbng ADR 0117). Consumed by osvbng as the `frr/` submodule.
Architecture decisions live in osvbng-context; read osvbng's CLAUDE.md
foundational rules 1 to 11 before the first change here, and cite ADRs
by number when a decision governs the change.

## Repo rules

- License is GPL-2.0-or-later, as FRR is. Every new file of ours gets
  the two-line SPDX header (copy from any file here). Patches are
  changes to FRR and carry FRR's licenses; they never enter
  osvbng-vpp (Apache-2.0) or osvbng (AGPL-3.0-or-later).
- A patch exists only for work that needs it, with that work's
  research note and ADR. A build option goes in `config.site`, never
  in a patch to `debian/rules`.
- Every patch is written to be offered upstream and carries the header
  block in README.md; `make check` enforces it.
- Conventional Commits, title only, imperative, no attribution
  trailers of any kind, and signed off (`git commit -s`): the PR gate
  fails a commit without its author's Signed-off-by
  (scripts/dco-check.sh). PRs are written for a public reader.
- Comments are for what the code cannot say. Plain ASCII, no em
  dashes, no emoji.
- Find the root cause; never tune past a symptom (osvbng's CLAUDE.md,
  rule 14). A timer, a retry, a wider tolerance or a sleep is never
  the answer to behaviour that is not understood: when something is
  slow, flaps or passes only some of the time, find the event that
  caused it from timestamped evidence of the component that did it,
  down to the line of code or the protocol rule, and remove that
  cause. An unstable test is a defect report about the product until
  proven otherwise. What is not yet understood is said so.
- Timers are the operator's (osvbng's CLAUDE.md, rule 15). The product
  never times failover or the subscriber dataplane with a timer of its
  own: the only timers on a failover or recovery path are the protocol
  timers the operator configured, and everything the product does
  there is started by the event that makes it possible. No hold time,
  settle delay, backoff, debounce or poll interval chosen in code
  decides when something recovers; where an event is missing, the
  work is to get the event. Tuning a timer is never a fix.

## Build

- `make frr-build`: the only artifact producer, on the build host.
  `make check`: what CI runs, on the project's own runner; no job runs
  on a GitHub-hosted runner.
- A pin move is a pull request: a point release of the pinned line at
  once (FRR's security fixes), a major line with the patch queue
  rebased and every patch's disposition listed.

## Working with osvbng

- osvbng moves its `frr/` pin in its own pull request after a change
  merges here, and its lab suites prove the build: FRR's own unit tests
  are not run by this build (`nocheck`), since FRR's CI runs them on
  the tag.
