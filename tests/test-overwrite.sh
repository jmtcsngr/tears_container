#!/bin/bash
#
# Writing over an existing data object. Against iRODS 4.2.11, tears -w
# replaces the object whether or not -f is given: the server does not
# refuse the create without the force flag. This test records that
# behaviour, so a change (for example with iRODS 4.3.4) is noticed.
#
# The new data is smaller than the old in one case and larger in the other,
# so a replacement that leaves old bytes behind is detected.
#
# Usage: test-overwrite.sh small|large

set -euo pipefail

source "$(dirname "$0")/lib.sh"

size=${1:?usage: $0 small|large}
data=$(data_file "$size")
# Start from the other test file, so that a replaced object is detectable
if [ "$size" = small ]; then other=$(data_file large); else other=$(data_file small); fi
obj="$IRODS_COLL/overwrite-$size"
out="$WORK_DIR/overwrite-$size.out"

for force in "" -f; do
    in_image tears -w "$obj" < "$other"

    cat "$data" | in_image tears $force -w "$obj" ||
        fail "overwrite ${force:-without -f} failed"

    in_image tears -r "$obj" > "$out"
    assert_same "$data" "$out"
    assert_irods_size "$obj" "$(stat -c %s "$data")"
    echo "Overwrite ${force:-without -f} replaced the object"

    icmd irm -f "$obj"
done

pass "overwrite replaces the object, with or without -f ($size)"
