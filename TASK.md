# TASK

## Goal
Build and release a dedicated AWX execution environment image with legacy SSH support enabled inside the container so AWX teams can use it only for outdated customer hosts.

## Milestones
- [x] Bootstrap repository structure and working conventions.
- [x] Create a minimal dedicated legacy EE image based on the official `awx-ee` image.
- [x] Add local build and verification scripts.
- [x] Add GitHub Actions CI for every commit and release on every tag.
- [x] Add GHCR publishing for tagged releases.
- [x] Document the simplified operating model in the README.
- [ ] Validate the image against a real customer legacy host.
- [ ] Publish the first tagged release to GHCR.

## Current focus
Run the simplified image against one real legacy customer host, then cut the first tag so GitHub Actions publishes the image to GHCR.
