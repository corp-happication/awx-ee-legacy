# Bootstrap legacy AWX EE repository
- Status: done
- Summary: Create a complete repository to build, test, and release a dedicated AWX execution environment for legacy SSH targets.
- Related task: Bootstrap repository, image definition, smoke tests, and CI/CD.

## Plan
- Define the EE image and legacy SSH control points.
- Add smoke-test fixtures for RSA-only and DSA-only SSH targets.
- Add CI/CD and operator documentation for closed environments.

## Log
- Confirmed the repository was empty and needed a full greenfield implementation.
- Chose a dedicated EE model so weak SSH compatibility stays isolated from the default platform image.
- Chose wrapper-based SSH executables with a dedicated config file so AWX can opt into legacy behavior per inventory group.
- Added a Docker-based smoke-test approach so the team can validate RSA-only and DSA-only server handshakes before release.
- Added a `Containerfile`, build scripts, release script, and GitLab CI pipeline for internal image delivery.
- Added AWX inventory examples and operator documentation for architecture, security, and air-gap rollout.
- Added disposable RSA and DSA SSH fixture definitions plus an Ansible smoke-test playbook.
- Hardened the pipeline to smoke-test and release the same saved image artifact.
- Tightened the DSA example so DSA host keys remain separate from DSA client-key authentication.
- Changed the default container crypto policy to `DEFAULT` and documented when to opt into `LEGACY`.
- Ran shell syntax checks for all repository shell scripts and fixture entrypoints.
- Did not run Docker-based smoke tests in this workspace because no internal mirrored base images or registry credentials were configured here.

## Outcome
- Repository scaffold was completed with image build, smoke tests, CI/CD, and operator docs.
- Follow-up: run the smoke tests in the internal environment, then validate with a real customer host.
