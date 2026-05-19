# Fix Ansible 2.9 module packaging issue and interpreter warning
- Status: done
- Summary: Investigate the `ansible.module_utils.six.moves` failure from AWX jobs using this legacy EE and reduce noisy interpreter warnings.
- Related task: Validate the image against real legacy-host behavior and make the EE reliable for Ansible 2.9 jobs.

## Plan
- Reproduce and inspect the Ansible 2.9 installation inside the EE.
- Identify whether the failure is caused by the EE packaging or by playbook configuration.
- Fix the image and documentation so AWX jobs use a compatible Ansible 2.9 environment.
- Reduce the interpreter discovery warning for modern test hosts.

## Log
- Reviewed the reported AWX error showing `ModuleNotFoundError: No module named 'ansible.module_utils.six.moves'` from the remote AnsiballZ payload.
- Confirmed the repo now builds a UBI9-based Ansible 2.9 EE with legacy SSH settings.
- Reproduced the failure outside AWX: stock `ansible==2.9.27` works on Python 3.9 but its vendored `ansible.module_utils.six` fails on Python 3.12 with the same `six.moves` import error.
- Verified that replacing Ansible 2.9's vendored `ansible.module_utils.six` with the newer 1.16.0 implementation fixes the Python 3.12 import problem while keeping Ansible 2.9 in place for Python 2.6 managed nodes.
- Added `/etc/ansible/ansible.cfg` with `interpreter_python = auto_silent` so modern test hosts stop printing the `platform-python` discovery warning unless a project-level override takes precedence.
- Updated the image build to copy the vendored `six` patch into the installed Ansible package.
- Updated image verification to check the patched `six` version, the interpreter config, and the existing SSH legacy settings.
- Added a GitHub Actions regression check that applies the vendored `six` patch to Ansible 2.9 on Python 3.12 and verifies `ansible.module_utils.six.moves` imports successfully.
- Rebuilt the image locally, reran `scripts/check-image.sh`, and reran the standalone Python 3.12 compatibility test successfully.

## Outcome
- The module failure is addressed in the EE image rather than the playbook.
- The interpreter warning is addressed by the image default config, subject to any project-level overrides in AWX.
- Follow-up: if the warning still appears in AWX after rebuilding the image, inspect the playbook repository and inventory for an overriding `ansible.cfg` or `ansible_python_interpreter` setting.
