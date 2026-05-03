# Simplify legacy AWX EE repository for GitHub Actions
- Status: done
- Summary: Align the repository with a simpler dedicated legacy EE design and GitHub-based CI/CD.
- Related task: Simplify the image build, remove unneeded repo structure, and publish tagged images to GHCR.

## Plan
- Replace the current image design with a minimal dedicated legacy EE based on the official AWX EE image.
- Remove repo parts that are not needed for the simplified approach.
- Replace GitLab CI with GitHub Actions for CI on commits and release on tags.
- Update README and task tracking to match the simpler operating model.

## Log
- Reviewed the current repository and the user feedback.
- Confirmed the user wants a simpler solution centered on the container-local OS crypto policy change.
- Confirmed the repo should target GitHub Actions and GHCR instead of GitLab CI and internal registry release.
- Replaced the container design with a minimal `awx-ee` based image that enables `LEGACY` crypto policy inside the container.
- Removed wrapper scripts, custom SSH config files, inventory examples, Compose smoke tests, and GitLab CI files.
- Added a minimal GitHub Actions workflow for CI on pushes and pull requests plus GHCR release on tags.
- Rewrote the README to document the simplified operating model and local usage.
- Ran shell syntax checks for the remaining local helper scripts.

## Outcome
- Repository now matches the simpler dedicated-image approach requested by the user.
- Follow-up: run one real build, register the image in AWX, and validate it against a customer legacy host before creating the first release tag.
