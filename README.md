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
