# iRODS tests

Functional tests of the tears image against an iRODS server. CI runs them in
`.github/workflows/test-build.yml`, against the `ghcr.io/wtsi-npg/ub-18.04-irods-4.2.11`
server container.

## Running

```bash
IMAGE=<image> IRODS_NETWORK=container:<iRODS server container id> tests/run-all.sh
```

`run-all.sh` runs `setup.sh`, then every test, and prints a summary of the failures.
Each test can also be run on its own, with the environment `lib.sh` lists.

## How they work

Each tool call is its own `docker run -i`, with pipes and `tee` on the host. This is how
the per-executable Singularity wrappers run tears in production. Containers run as the
calling user, with a mounted home directory that holds `~/.irods`.

`setup.sh` builds a test-only image: the image under test plus `irods-icommands` of the
same version. It is used to log in and to check results.

Test data is random: 4 KiB (small) and 50 MiB (large). Every test except `no-stdin`
runs with both.

## Tests

| Test             | Checks                                                                     |
|------------------|----------------------------------------------------------------------------|
| `roundtrip`      | Write with `tears -w`, check the size in iRODS, read back with `tears -r`  |
| `split-write`    | `tee` one stream into two tears writers, a local copy and `md5sum`         |
| `split-read`     | `tears -r` into `tee`, keeping a local copy                                |
| `overwrite`      | Writing over an existing object, with and without `-f`                     |
| `default-server` | Round trip with `-d`                                                       |
| `no-stdin`       | Without `docker run -i`, tears writes an empty object                      |

## Notes and findings

### Network

Without `-d`, tears asks the server for the resource host and reconnects to it. The test
server reports `localhost`. So the test containers share the server container's network
namespace (`--network container:<id>`) and connect to `localhost`. This keeps the default
path, without `-d`, under test.

### Overwrite and `-f`

Against iRODS 4.2.11, `tears -w` replaces an existing object without `-f`. The server
does not refuse the create without the force flag. The content is fully replaced, whether
the new data is smaller or larger. The test records this, so a change is noticed.

Tested as a user with admin rights only. Recheck with iRODS 4.3.4. See issue #4.

### stdin

Without `docker run -i`, the container gets no stdin. `tears -w` then creates an empty
object and exits 0. Singularity passes stdin through.

### Splitting streams and pipefail

`pipefail` does not see the exit status of a process substitution such as
`>(tears -w ...)`, and bash does not wait for it. A failed tears there goes unnoticed. The
split tests use named pipes, background jobs and `wait` instead.
