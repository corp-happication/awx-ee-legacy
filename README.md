# AWX Legacy SSH Execution Environment

This repository builds a dedicated AWX execution environment image for legacy customer hosts that still require old SSH algorithms.

The repository is intentionally simple:

- start from the official `quay.io/ansible/awx-ee` image
- enable legacy crypto inside the container with `update-crypto-policies --set LEGACY`
- keep the change isolated to this dedicated image
- publish tagged releases to GHCR with GitHub Actions

## Why this repo exists

Some customer servers are too old to work with the default crypto policy in the standard AWX execution environment.

The goal is not to weaken the controller host or every execution environment. The goal is to build one separate image that your AWX team can register and use only for those old targets.

## What changed from the previous design

This repository no longer ships extra SSH wrapper scripts, custom SSH config files, or inventory example files.

For your stated requirement, the container-local OS crypto policy change is the main feature. That keeps the repo small and easy to maintain.

If a specific target still needs extra SSH arguments later, set them directly in AWX inventory or host variables for that target. That tuning is customer-specific, so it is not baked into this repository.

## Image definition

The image is defined in `Containerfile` and is intentionally minimal:

1. start from `quay.io/ansible/awx-ee:24.6.1`
2. switch to `root`
3. run `update-crypto-policies --set LEGACY`
4. switch back to `USER 1000`

The base image version is pinned on purpose. When you want to move to a newer upstream AWX EE image, change the tag in `Containerfile` and let GitHub Actions build and verify it.

## Local usage

Build the image:

- `./scripts/build-image.sh`

Verify the image locally:

- `./scripts/check-image.sh`

By default these scripts use:
- image name: `awx-ee-legacy`
- image tag: `local`

You can override them with environment variables if needed:
- `IMAGE_NAME`
- `IMAGE_TAG`

## GitHub Actions

The workflow is in `.github/workflows/ci-release.yml`.

### CI
For every push and pull request, GitHub Actions:
- validates the shell scripts
- builds the image
- verifies that the image still runs as user `1000`
- verifies that the container crypto policy is `LEGACY`

### Release
For every pushed git tag, GitHub Actions:
- rebuilds the image
- pushes it to `ghcr.io/<owner>/<repo>:<tag>`
- creates a GitHub Release for the tag

## How to use in AWX

1. Build or pull the image.
2. Register it in AWX as a separate execution environment.
3. Use that execution environment only for job templates that target the approved legacy hosts.

That is all this repository is trying to solve.

## Notes

- This image is intentionally weaker than your standard EE, so keep it separate.
- Use it only for legacy targets.
- Validate it against a real customer host before broad rollout.
- If `LEGACY` alone is not enough for one special host, add host-specific SSH arguments in AWX instead of making this repository complex again.

## Repository layout

- `Containerfile` — the custom legacy EE image
- `scripts/build-image.sh` — local image build helper
- `scripts/check-image.sh` — local verification helper
- `.github/workflows/ci-release.yml` — CI on commits and release on tags
- `TASK.md` — milestone tracker
- `docs/session/` — session history
