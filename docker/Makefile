# Adapted from https://github.com/wtsi-npg/samtools_container

TAG=$(shell git describe --always)
ifeq ($(GITHUB_ACTIONS),true)
DOCKER_REGISTRY?=ghcr.io
DOCKER_USER?=$(GITHUB_REPOSITORY_OWNER)
else
DOCKER_REGISTRY?=docker.io
DOCKER_USER?=wsinpg
endif

NOW=$(shell date --utc --iso-8601=seconds)

DOCKER_PREFIX?=$(DOCKER_REGISTRY)/$(DOCKER_USER)
DOCKER_ARGS ?= --progress=plain --rm

.PHONY: all clean push remote-clean

image_names := tears

git_url=$(shell git remote get-url origin)
git_commit=$(shell git log --pretty=format:'%H' -n 1)

# One image per iRODS client version. Each is tagged $(TAG)-irods-<version>.
# A client only works with a server of the same iRODS version.
IRODS_VERSIONS := 4.2.11
# The variant that is also tagged "latest"
LATEST_IRODS_VERSION := 4.2.11

# Base image and iRODS package revision (the "-N~<codename>" suffix) per iRODS version
BASE_IMAGE_4.2.11 := ubuntu:18.04
IRODS_PKG_REV_4.2.11 := 1

TEARS_VERSION := 1.3.1

images := $(foreach v,$(IRODS_VERSIONS),tears.$(TAG)-irods-$(v))
remote := $(addsuffix .pushed, $(images))

all: $(images)

push: $(remote)

$(images): tears.$(TAG)-irods-%: Dockerfile
	docker buildx build $(DOCKER_ARGS) \
	--load \
	--build-arg BASE_IMAGE=$(BASE_IMAGE_$*) \
	--build-arg IRODS_VERSION=$* \
	--build-arg IRODS_PKG_REV=$(IRODS_PKG_REV_$*) \
	--build-arg TEARS_VERSION=$(TEARS_VERSION) \
	--label org.opencontainers.image.title=$(image_names) \
	--label org.opencontainers.image.source=$(git_url) \
	--label org.opencontainers.image.revision=$(git_commit) \
	--label org.opencontainers.image.version=$(TAG)-irods-$* \
	--label org.opencontainers.image.created=$(NOW) \
	--label org.opencontainers.image.vendor=npg.sanger.ac.uk \
	$(if $(filter $*,$(LATEST_IRODS_VERSION)),--tag $(DOCKER_PREFIX)/tears:latest) \
	--tag $(DOCKER_PREFIX)/tears:$(TAG)-irods-$* --file $< .
	touch $@

$(remote): tears.$(TAG)-irods-%.pushed: tears.$(TAG)-irods-%
	docker push $(DOCKER_PREFIX)/tears:$(TAG)-irods-$*
	$(if $(filter $*,$(LATEST_IRODS_VERSION)),docker push $(DOCKER_PREFIX)/tears:latest)
	touch $@

remote-clean:
	rm -f $(remote)

clean:
	rm -f $(foreach image_name,$(image_names), $(image_name)*)
