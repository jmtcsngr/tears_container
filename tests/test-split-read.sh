#!/bin/bash
#
# Read a data object with tears and split the stream with tee into a local
# file and md5sum. Both must match the original.
#
# Usage: test-split-read.sh small|large

set -euo pipefail

source "$(dirname "$0")/lib.sh"

size=${1:?usage: $0 small|large}
data=$(data_file "$size")
obj="$IRODS_COLL/split-read-$size"
local_copy="$WORK_DIR/split-read-$size.local"

in_image tears -w "$obj" < "$data"

md5=$(in_image tears -r "$obj" | tee "$local_copy" | md5sum | cut -d' ' -f1)

[ "$md5" = "$(md5_of "$data")" ] || fail "md5sum of the stream differs from the original"
assert_same "$data" "$local_copy"

pass "split on read ($size)"
