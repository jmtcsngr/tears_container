#!/bin/bash
#
# Write a file to iRODS with tears, read it back and compare.
#
# Usage: test-roundtrip.sh small|large

set -euo pipefail

source "$(dirname "$0")/lib.sh"

size=${1:?usage: $0 small|large}
data=$(data_file "$size")
obj="$IRODS_COLL/roundtrip-$size"
out="$WORK_DIR/roundtrip-$size.out"

in_image tears -w "$obj" < "$data"
assert_irods_size "$obj" "$(stat -c %s "$data")"

in_image tears -r "$obj" > "$out"
assert_same "$data" "$out"

pass "round trip ($size)"
