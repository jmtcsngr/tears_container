#!/bin/bash
#
# Round trip with -d, which makes tears use the server in the iRODS
# environment instead of choosing one.
#
# Usage: test-default-server.sh small|large

set -euo pipefail

source "$(dirname "$0")/lib.sh"

size=${1:?usage: $0 small|large}
data=$(data_file "$size")
obj="$IRODS_COLL/default-server-$size"
out="$WORK_DIR/default-server-$size.out"

in_image tears -d -w "$obj" < "$data"
in_image tears -d -r "$obj" > "$out"
assert_same "$data" "$out"

pass "default server, -d ($size)"
