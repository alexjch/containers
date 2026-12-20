#!/bin/bash
#
# Create a podman network if it does not exist yet.
# Usage: ensure-network.sh [NETWORK]    (default: jenkins-net)

set -euo pipefail

network="${1:-jenkins-net}"

# "network exists" returns 0 if found, 1 if not, anything else is a real error.
rc=0
podman network exists "$network" || rc=$?

case "$rc" in
    0) echo "Network '$network' already exists." ;;
    1) podman network create "$network" >/dev/null
       echo "Network '$network' created." ;;
    *) echo "Could not check network '$network' (podman exit code $rc)." >&2
       exit "$rc" ;;
esac
