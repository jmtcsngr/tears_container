# Adapted from https://github.com/wtsi-npg/samtools_container

# Per-variant build args. The Makefile sets them for each iRODS version;
# the defaults build the iRODS 4.2.11 image.
ARG BASE_IMAGE=ubuntu:18.04
ARG IRODS_VERSION=4.2.11
# Debian revision of the iRODS packages: 4.2.11 is "-1~<codename>"
ARG IRODS_PKG_REV=1

# Tool versions, the same for every image
ARG TEARS_VERSION=1.3.1

FROM ${BASE_IMAGE} AS tears_build

# Build-time only: not kept in the image's environment
ARG DEBIAN_FRONTEND=noninteractive
ARG IRODS_VERSION
ARG IRODS_PKG_REV
ARG TEARS_VERSION

RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -qq -y --no-install-recommends \
      ca-certificates \
      autoconf \
      automake \
      build-essential \
      libssl-dev \
      curl \
      dirmngr \
      gpg \
      gpg-agent

RUN . /etc/os-release && \
    mkdir -p /etc/apt/keyrings && \
    curl -sSL https://packages.irods.org/irods-signing-key.asc |\
    gpg --dearmor -o /etc/apt/keyrings/irods.gpg && \
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/irods.gpg] https://packages.irods.org/apt/ ${VERSION_CODENAME} main" \
      > /etc/apt/sources.list.d/renci-irods.list && \
    apt-get update && \
    apt-get install -q -y --no-install-recommends \
    irods-dev="${IRODS_VERSION}-${IRODS_PKG_REV}~${VERSION_CODENAME}" \
    irods-runtime="${IRODS_VERSION}-${IRODS_PKG_REV}~${VERSION_CODENAME}"

# configure finds iRODS through rodsVersion.h, which the iRODS packages
# install under /usr/include/irods
RUN cd /tmp && \
    curl -sSL -o tears-${TEARS_VERSION}.tar.gz \
      "https://github.com/whitwham/tears/archive/refs/tags/v${TEARS_VERSION}.tar.gz" && \
    tar xzf tears-${TEARS_VERSION}.tar.gz && \
    cd tears-${TEARS_VERSION} && \
    autoreconf -fi && \
    ./configure CPPFLAGS="-I/usr/include/irods" && \
    make -j"$(nproc)" && \
    make install

#
# Next stage: make everything smaller
#
FROM ${BASE_IMAGE}

# Build-time only: not kept in the image's environment
ARG DEBIAN_FRONTEND=noninteractive
ARG IRODS_VERSION
ARG IRODS_PKG_REV

# gpg is only needed to add the iRODS apt repository; it is removed again afterwards.
RUN . /etc/os-release && \
    apt-get update && \
    apt-get upgrade -y && \
    apt-get install -qq -y --no-install-recommends \
      ca-certificates \
      curl \
      gpg \
      locales && \
    locale-gen en_GB en_GB.UTF-8 && \
    localedef -i en_GB -c -f UTF-8 -A /usr/share/locale/locale.alias en_GB.UTF-8 && \
    mkdir -p /etc/apt/keyrings && \
    curl -sSL https://packages.irods.org/irods-signing-key.asc |\
    gpg --dearmor -o /etc/apt/keyrings/irods.gpg && \
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/irods.gpg] https://packages.irods.org/apt/ ${VERSION_CODENAME} main" \
      > /etc/apt/sources.list.d/renci-irods.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
      irods-runtime="${IRODS_VERSION}-${IRODS_PKG_REV}~${VERSION_CODENAME}" && \
    apt-mark auto gpg && \
    apt-get autoremove --purge -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

ENV LANG=en_GB.UTF-8 \
    LANGUAGE=en_GB \
    LC_ALL=en_GB.UTF-8

COPY --from=tears_build /usr/local /usr/local

# Create and switch to New user
ARG USER=appuser
ARG UID=1000
ARG GID=$UID

# Ubuntu 24.04 images ship an "ubuntu" user with UID/GID 1000; remove it so ours can take that ID
RUN if id ubuntu >/dev/null 2>&1; then userdel --remove ubuntu; fi && \
    groupadd --gid $GID $USER && \
    useradd --uid $UID --gid $GID --shell /bin/bash --create-home $USER

USER $USER

CMD ["/bin/bash"]
