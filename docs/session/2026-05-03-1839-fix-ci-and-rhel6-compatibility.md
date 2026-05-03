# Fix GitHub Actions and improve RHEL 6 compatibility
- Status: done
- Summary: Fix GitHub Actions execution issues and strengthen the legacy EE image for older SSH servers including RHEL 6 era targets.
- Related task: Validate CI and release behavior and improve practical legacy SSH compatibility.

## Plan
- Fix GitHub Actions so script execution does not rely on executable bits.
- Harden release behavior for GHCR tag publishing.
- Add a minimal SSH client compatibility drop-in for older servers.
- Update local image verification and documentation.

## Log
- Investigated the GitHub Actions failure caused by direct execution of non-executable shell scripts.
- Reviewed the simplified image approach against RHEL 6 era SSH behavior.
- Chose to keep the repo simple while adding one SSH client drop-in for compatibility gaps left by `LEGACY` policy alone.
- Changed GitHub Actions to invoke helper scripts with `sh` so CI no longer depends on executable bits.
- Added GHCR release-tag validation so release tags must also be valid OCI image tags.
- Added `.gitattributes` to normalize line endings for shell scripts and workflow files.
- Added `files/ssh/99-awx-ee-legacy.conf` to re-enable `ssh-dss`, `diffie-hellman-group1-sha1`, and a lower RSA size floor while keeping the repo small.
- Upgraded `scripts/check-image.sh` to verify effective OpenSSH client behavior with `ssh -G` instead of checking only the crypto policy name.
- Fixed local Windows Git Bash path-conversion behavior in `scripts/check-image.sh`.
- Successfully built the image locally and ran the verification script successfully.

## Outcome
- GitHub Actions and local verification flow were hardened.
- The image now covers the common RHEL 6 era compatibility gaps that `LEGACY` policy alone did not address.
- Follow-up: validate the image against a real legacy customer host and then create the next release tag.
