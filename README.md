# AWX Legacy SSH Execution Environment

This repository builds a dedicated AWX execution environment image for legacy customer hosts that still require old SSH algorithms **and** older Python interpreters (e.g. Python 2.6 on RHEL 6).

The image does four things together:

- pins Ansible to `2.9.27`, the last release that supports Python 2.6 on managed nodes
- patches Ansible 2.9's vendored `ansible.module_utils.six` to version `1.16.0` so modules also run on newer Python 3.12-era test hosts
- sets the container crypto policy to `LEGACY`
- adds one OpenSSH client drop-in with older algorithms commonly needed by RHEL 6 era servers

## Why this repo exists

Some customer servers are too old to work with the default crypto policy, the default OpenSSH client behavior, and the Python interpreter assumed by a modern AWX execution environment.

The standard AWX EE ships ansible-core 2.12+, which refuses to run against managed nodes on Python < 2.7. RHEL 6 targets that still have only `python` 2.6.6 fail with:

```
ansible-core requires a minimum of Python2 version 2.7 or Python3 version 3.5.
Current version: 2.6.6
```

The goal of this repo is not to weaken the controller host or every execution environment. The goal is one separate image that your AWX team can register and use only for those old targets.

## Why Ansible 2.9

Ansible 2.9.x is the last release line that supports Python 2.6 as a managed-node interpreter. Starting with the 2.10 / ansible-core 2.11 split, the minimum became Python 2.7 / 3.5. Since the customer host cannot be upgraded, the EE itself has to ride the older Ansible line. This EE is intentionally "ultra-legacy" — modern collections (`community.general`, `ansible.posix`, etc.) and ansible-core 2.10+ features (FQCN-only modules, newer plugin APIs) are **not** available here. Keep your standard EE for everything else.

## Image definition

The image is defined in `Containerfile`:

1. start from `registry.access.redhat.com/ubi9/ubi:latest` (UBI9 — its OpenSSH 8.7p1 backport supports the `RequiredRSASize` directive; UBI8's OpenSSH 8.0 does not)
2. install Python 3.9, OpenSSH client, `crypto-policies-scripts`, and supporting tools
3. install `ansible==2.9.27`, `ansible-runner==2.3.6`, plus pinned `jinja2<3.1` / `MarkupSafe<2.1` (Ansible 2.9 is incompatible with Jinja2 3.1+)
4. replace Ansible 2.9's vendored `ansible.module_utils.six` with the newer `1.16.0` implementation so remote modules keep working on Python 3.12-era systems
5. install `/etc/ansible/ansible.cfg` with `interpreter_python = auto_silent` so modern test hosts stop emitting the noisy interpreter discovery warning unless a project-level `ansible.cfg` or inventory variable overrides it
6. create the AWX runner user (UID 1000, GID 0) and `/runner` workdir
7. copy the SSH client compatibility file into `/etc/ssh/ssh_config.d/`
8. run `update-crypto-policies --set LEGACY`
9. switch to `USER 1000`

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
- patch Ansible 2.9 so its remote payloads still work on Python 3.12-era test hosts
- default interpreter discovery to `auto_silent` so modern hosts stop printing the `platform-python` deprecation warning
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
- verifies that the Ansible 2.9 vendored `six` patch is installed
- verifies that `/etc/ansible/ansible.cfg` defaults interpreter discovery to `auto_silent`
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

If your playbook project ships its own `ansible.cfg` or sets `ansible_python_interpreter` in inventory, those settings override the image default.

That is all this repository is trying to solve.

## Notes

- This image is intentionally weaker than your standard EE, so keep it separate.
- Use it only for legacy targets.
- Modern collections and ansible-core 2.10+ features are not available in this EE — keep your standard EE for everything else.
- Validate it against a real customer host before broad rollout.
- If this image still is not enough for one special host, add host-specific SSH arguments in AWX instead of making this repository much larger again.

## Repository layout

- `Containerfile` — the custom legacy EE image
- `files/ansible/ansible.cfg` — default Ansible settings for quieter interpreter discovery
- `files/ansible/module_utils/six/__init__.py` — vendored `six` patch for Ansible 2.9 on Python 3.12-era targets
- `files/ssh/99-awx-ee-legacy.conf` — minimal SSH client compatibility drop-in
- `scripts/build-image.sh` — local image build helper
- `scripts/check-image.sh` — local verification helper
- `.github/workflows/ci-release.yml` — CI on commits and release on tags
- `.gitattributes` — line-ending normalization for CI-safe shell scripts
- `TASK.md` — milestone tracker
- `docs/session/` — session history
