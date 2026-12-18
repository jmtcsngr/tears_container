# tears Docker images

## Origin

Heavily based on [wtsi-npg/samtools_container](https://github.com/wtsi-npg/samtools_container):
the Dockerfile, Makefile and CI follow its structure and reuse much of its code.

## The images

Docker images of [tears](https://github.com/whitwham/tears), a program to
stream data in to or out of iRODS.

There is one image per iRODS client version, tagged
`<release>-irods-<iRODS version>`. A client only works with a server of the
same iRODS version.

| iRODS | Base image   | Tag                       |
|-------|--------------|---------------------------|
| 4.2.11| Ubuntu 18.04 | `<release>-irods-4.2.11`, `latest` |

The images do not include Singularity wrappers. The executables to wrap,
all in `/usr/local/bin`, are:

    tears

## Build instructions

A makefile is supplied that will build the images and add metadata based
on `git describe`.

    cd ./docker
    make

## Licence

GPL-3.0, the same as tears. See [LICENSE](LICENSE).
