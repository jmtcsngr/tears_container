#!/bin/bash
#
# Without "docker run -i" the container's stdin is not connected: tears sees
# an empty input and writes an empty data object without any error. This
# documents the trap, and shows that the tests would catch it.
#
# Singularity passes stdin through, so the wrappers are not affected.

set -euo pipefail

source "$(dirname "$0")/lib.sh"

data=$(data_file small)
obj="$IRODS_COLL/no-stdin"

# Deliberately no -i
docker run "${DOCKER_RUN_ARGS[@]}" "$IMAGE" tears -w "$obj" < "$data"

assert_irods_size "$obj" 0

pass "without docker run -i, tears writes an empty object"
