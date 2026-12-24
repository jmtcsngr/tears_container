#!/bin/bash
#
# Prepare the iRODS tests: build the iCommands test image, log in to the
# iRODS server, create the test collection and the test data files.

set -euo pipefail

source "$(dirname "$0")/lib.sh"

# The test image adds iCommands of the same version as the image's iRODS
# client. The image keeps its iRODS apt source, so only an update is needed.
irods_pkg_version=$(docker run --rm "$IMAGE" dpkg-query -W -f '${Version}' irods-runtime)
echo "### Building $ICOMMANDS_IMAGE with irods-icommands $irods_pkg_version"
docker build --progress=plain -t "$ICOMMANDS_IMAGE" - <<EOF
FROM $IMAGE
USER root
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      irods-icommands=$irods_pkg_version && \
    rm -rf /var/lib/apt/lists/*
EOF

echo "### Logging in to iRODS"
# Credentials of the wtsi-npg iRODS test server image
mkdir -p "$IRODS_HOME_DIR/.irods"
cat > "$IRODS_HOME_DIR/.irods/irods_environment.json" <<'EOF'
{
    "irods_host": "localhost",
    "irods_port": 1247,
    "irods_user_name": "irods",
    "irods_zone_name": "testZone",
    "irods_home": "/testZone/home/irods"
}
EOF
# iinit reads the password from a terminal: script provides one
echo "irods" | docker run -i "${DOCKER_RUN_ARGS[@]}" "$ICOMMANDS_IMAGE" \
    script -q -c iinit /dev/null
icmd ils

icmd imkdir -p "$IRODS_COLL"
echo "### Test collection: $IRODS_COLL"

echo "### Making test data"
# small: well under the 32 MiB iRODS single-buffer threshold; large: above it
head -c 4K /dev/urandom > "$(data_file small)"
head -c 50M /dev/urandom > "$(data_file large)"
ls -l "$WORK_DIR"/data-*
