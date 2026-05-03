# AWX Legacy SSH Execution Environment

This repository builds a dedicated AWX execution environment image for legacy customer hosts that still require old SSH algorithms.

The repository stays intentionally small, but it now does two things inside the image instead of only one:

- sets the container crypto policy to `LEGACY`
- adds one OpenSSH client drop-in with older algorithms commonly needed by RHEL 6 era servers

## Why this repo exists

Some customer servers are too old to work with the default crypto policy and default OpenSSH client behavior in the standard AWX execution environment.

The goal is not to weaken the controller host or every execution environment. The goal is to build one separate image that your AWX team can register and use only for those old targets.

## Image definition

The image is defined in `Containerfile` and is still intentionally simple:

1. start from `quay.io/ansible/awx-ee:24.6.1`
2. switch to `root`
3. copy one SSH client compatibility file into `/etc/ssh/ssh_config.d/`
4. run `update-crypto-policies --set LEGACY`
5. switch back to `USER 1000`

Together, the `LEGACY` crypto policy and the SSH compatibility drop-in enable older algorithms commonly needed by very old servers, including many RHEL 6 era SSH daemons:

- `ssh-rsa`
- `ssh-dss`
- `diffie-hellman-group14-sha1`
- `diffie-hellman-group-exchange-sha1`
- `diffie-hellman-group1-sha1`
- legacy CBC ciphers
- legacy SHA1 MACs
- `RequiredRSASize 1024`

## Important compatibility note

This repository is designed to cover a wider range of very old targets than `LEGACY` policy alone.

That said, I still cannot honestly guarantee every ancient server variant without testing against a real host. There are too many combinations of OpenSSH version, host key type, key length, and disabled server-side features.

What this repository now does is:
- cover the common RHEL 6 era compatibility gaps left by `LEGACY` policy alone
- verify the effective OpenSSH client configuration in CI
- keep the repo much simpler than the earlier wrapper-based design

If one specific host still fails after this image is used, then that host likely needs an extra AWX host-level SSH argument rather than a bigger repository redesign.

## Local usage

Build the image:

- `sh scripts/build-image.sh`

Verify the image locally:

- `sh scripts/check-image.sh`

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
- verifies that the image default user is still `1000`
- verifies that the container crypto policy is `LEGACY`
- verifies that the effective SSH client config contains the legacy algorithms expected by this repo

### Release
For every pushed git tag, GitHub Actions:
- rebuilds the image
- pushes it to `ghcr.io/<owner>/<repo>:<tag>`
- creates a GitHub Release for the tag

Use tag names that are also valid OCI image tags, for example `v1.0.0`.

## How to use in AWX

1. Build or pull the image.
2. Register it in AWX as a separate execution environment.
3. Use that execution environment only for job templates that target the approved legacy hosts.

That is all this repository is trying to solve.

## Notes

- This image is intentionally weaker than your standard EE, so keep it separate.
- Use it only for legacy targets.
- Validate it against a real customer host before broad rollout.
- If this image still is not enough for one special host, add host-specific SSH arguments in AWX instead of making this repository much larger again.

## Repository layout

- `Containerfile` — the custom legacy EE image
- `files/ssh/99-awx-ee-legacy.conf` — minimal SSH client compatibility drop-in
- `scripts/build-image.sh` — local image build helper
- `scripts/check-image.sh` — local verification helper
- `.github/workflows/ci-release.yml` — CI on commits and release on tags
- `.gitattributes` — line-ending normalization for CI-safe shell scripts
- `TASK.md` — milestone tracker
- `docs/session/` — session history
