# Woodpecker CI

[Documentation](README.md)

Woodpecker owns hosted validation. [`.woodpecker/woodpecker.yml`](../.woodpecker/woodpecker.yml)
runs the locked Linux `devenv test`, explicit Python 3.11 and 3.15 compatibility
steps, source and workflow policy, hadolint and build-only runtime and devcontainer
image checks. Each pinned Debian Trixie image
asserts its interpreter version before running `make PYTHON=python3 check test-all`.
Test subprocesses resolve the same image interpreter. Fixtures receive private
HOME/XDG/TMPDIR paths; no host library or Docker socket is mounted.

`bash scripts/ci/check-python.sh 3.11` (or `3.15`) is the lane entrypoint. It
requires the real domain backend before invoking tests, so a missing core tool
cannot silently turn the functional suite into a skip. Existing optional format
or codec skips remain visible in unittest output. Native job logs retain the
combined check/test output and the producer exit code; the helper removes its
private temporary report and environment on success or failure.

Both compatibility lanes reuse `scripts/build-imagemagick.sh` and the tracked build dependency list to build the same pinned ImageMagick 7 source as the runtime Dockerfile. Debian Trixie HEIF plugin packages follow the existing runtime Dockerfile. Each lane builds into its own `/tmp/ci-imagemagick` prefix with two compiler jobs; compiled output is not shared across image ABIs, and nothing is cached between pipelines. Each lane requires `magick` and prints `magick -version` before running the suite. Optional delegates remain subject to the actual test report.

`bash scripts/ci/check-policy.sh` runs the same pinned shared maintained-source
policy as the retired hosted Source lint workflow, followed by actionlint 1.7.12 and
zizmor 1.33.1 with offline medium-severity/medium-confidence thresholds. It
fetches immutable tooling revision `cbe2f2d4e393819c9041853aee2b055807fec90d`, uses
Ruff 0.17.7 and its locked Node dependencies, and removes invocation-owned
tooling, caches and the Python environment. Checks are credential-free.

## Repository CI groups

Use the [shared CI vocabulary](https://github.com/bolens/.github/blob/main/docs/woodpecker-transition.md#ci-organization):
`validate`, `test`, `site` and `publish` identify purpose, with descriptive
subgroups. These labels preserve existing workflow and protected-status names.

The workflow file `.woodpecker/woodpecker.yml` keeps the protected status
`ci/woodpecker/pr/woodpecker`. Use these canonical entrypoints for local
reproduction and Woodpecker execution:

| Phase / group | Woodpecker step | Local entrypoint |
| --- | --- | --- |
| `validate` / development | `development-environment` | `devenv test` |
| `validate` / source and workflow policy | `source-and-workflow-policy` | `bash scripts/ci/check-policy.sh` |
| `validate` / containers | `container-lint` | `hadolint --failure-threshold warning Dockerfile` (and `.devcontainer/Dockerfile`) |
| `validate` / runtime image | `runtime-image` (Docker-relevant paths, manual) | `make test-docker` |
| `validate` / devcontainer image | `devcontainer-image` (`.devcontainer/**`, manual) | `docker build .devcontainer` |
| `validate` / Windows checkout | `windows.yml` `checkout-integrity` | `git status --porcelain=v1 --untracked-files=no`; `git ls-files --eol` |
| `validate` / macOS checkout | `macos.yml` `checkout-integrity` (cron `os-checks` or manual `UTILS_OS_CHECKS`) | same as Windows |
| `test` / Python 3.11 | `test-python-3-11` | `bash scripts/ci/check-python.sh 3.11` |
| `test` / Python 3.15 | `test-python-3-15` | `bash scripts/ci/check-python.sh 3.15` |
| `site` / generated site | `make check` in the Python steps; GitHub Pages deploys `site/` on main | `make check` |
| `publish` / runtime container | GitHub Docker workflow on main, schedule or dispatch | `make test-docker`; publication stays on trusted main |

The Python helper delegates to the existing `make check test-all` command rather
than copying tests. Local compatibility reproduction requires the selected
interpreter first on PATH and the same real backend packages as the lane image.
The policy helper uses public downloads into a private temporary directory; it
does not install tools into the developer's environment.

The image steps use the unprivileged Kaniko plugin with `dry-run`; they build
without pushing and without credentials. They do not run the built image:
Woodpecker has no Docker daemon for that. `windows.yml` runs on the win01 agent
with Git only and verifies that the NTFS checkout is clean and LF-normalized
(`* text=auto eol=lf`). The product targets GNU/Linux; neither OS lane runs it.
`macos.yml` applies the same checks on mac01, which is still being provisioned.

## Delivery boundary

Require actual native PR and genuine-main success for
`ci/woodpecker/pr/woodpecker`. GitHub Actions keeps only what needs GitHub:

- [Docker](../.github/workflows/docker.yml) publishes the runtime image to GHCR on
  main pushes and manual dispatch, after `make test-docker`
  of the exact image.
- [Pages](../.github/workflows/pages.yml) deploys `site/` on main pushes that
  change it, or on dispatch. Woodpecker's `make check` verifies the committed
  site before merge.
- [Development environment](../.github/workflows/devenv.yml) is a manual
  fallback (`workflow_dispatch` only) for macOS `devenv test` and for running the
  Linux development and devcontainer images. Woodpecker cannot run a freshly
  built image, and mac01 has no Nix yet. Dispatch it for devcontainer or devenv
  changes until mac01 gets Nix.
- Spec Kit and maintainer auto-assignment remain on GitHub.
- [Pull request labels](../.github/workflows/pr-labeler.yml) label
  same-repository pull requests by changed area from `.github/labeler.yml`.

The hosted CI, Source lint and pull-request Docker workflows are removed. The
hosted ImageMagick preparation job and its compile cache went with CI: both
Woodpecker test steps build the same pinned revision from the same script and
dependency list. Test evidence is the Woodpecker step log. This change creates
no release tag or product version. Recover through a corrective or revert PR
without changing media.
