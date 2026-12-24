#!/bin/bash
#
# Split one stream with tee into two tears writers, a local file and md5sum,
# all at the same time. Every copy must match the input.
#
# The writers read from named pipes and run as background jobs, so that their
# exit codes can be checked with wait: pipefail does not see the exit codes
# of process substitutions such as >(tears -w ...).
#
# Usage: test-split-write.sh small|large

set -euo pipefail

source "$(dirname "$0")/lib.sh"

size=${1:?usage: $0 small|large}
data=$(data_file "$size")
obj_a="$IRODS_COLL/split-write-a-$size"
obj_b="$IRODS_COLL/split-write-b-$size"
fifo_a="$WORK_DIR/split-write-a-$size.fifo"
fifo_b="$WORK_DIR/split-write-b-$size.fifo"
local_copy="$WORK_DIR/split-write-$size.local"

rm -f "$fifo_a" "$fifo_b"
mkfifo "$fifo_a" "$fifo_b"

in_image tears -w "$obj_a" < "$fifo_a" &
pid_a=$!
in_image tears -w "$obj_b" < "$fifo_b" &
pid_b=$!

md5=$(tee "$fifo_a" "$fifo_b" "$local_copy" < "$data" | md5sum | cut -d' ' -f1)

wait "$pid_a" || fail "tears writer A exited with $?"
wait "$pid_b" || fail "tears writer B exited with $?"

[ "$md5" = "$(md5_of "$data")" ] || fail "md5sum of the stream differs from the input"
assert_same "$data" "$local_copy"

for obj in "$obj_a" "$obj_b"; do
    in_image tears -r "$obj" > "$WORK_DIR/split-write-back-$size"
    assert_same "$data" "$WORK_DIR/split-write-back-$size"
done

pass "split on write ($size)"
