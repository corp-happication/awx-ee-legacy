#!/bin/sh
set -eu

IMAGE_NAME="${IMAGE_NAME:-awx-ee-legacy}"
IMAGE_TAG="${IMAGE_TAG:-local}"

printf 'Checking %s:%s\n' "${IMAGE_NAME}" "${IMAGE_TAG}"

DEFAULT_USER="$(docker image inspect "${IMAGE_NAME}:${IMAGE_TAG}" --format '{{.Config.User}}')"
test "${DEFAULT_USER}" = "1000"

MSYS_NO_PATHCONV=1 docker run --rm --user 0 --entrypoint=/bin/sh "${IMAGE_NAME}:${IMAGE_TAG}" -lc '
  set -eux
  test "$(update-crypto-policies --show)" = "LEGACY"
  echo "----- ansible --version -----"
  ansible --version
  echo "----- end ansible --version -----"
  ansible --version 2>/dev/null | head -n1 | grep -Eq "^ansible 2\.9\."
  python3 -c "from ansible.module_utils.six.moves import shlex_quote; import ansible.module_utils.six as sixmod; assert sixmod._BUNDLED_METADATA[\"version\"] == \"1.16.0\"; assert shlex_quote(\"a b\") == chr(39) + \"a b\" + chr(39); print(\"ansible.module_utils.six patch ok\")"
  tr -d "\r" < /etc/ansible/ansible.cfg | grep -Eq "^interpreter_python *= *auto_silent$"
  ssh -G legacy-host > /tmp/ssh-config.txt 2>/dev/null
  echo "----- ssh -G legacy-host -----"
  cat /tmp/ssh-config.txt
  echo "----- end ssh -G legacy-host -----"
  grep -Eq "^hostkeyalgorithms .*ssh-rsa" /tmp/ssh-config.txt
  grep -Eq "^hostkeyalgorithms .*ssh-dss" /tmp/ssh-config.txt
  grep -Eq "^pubkeyacceptedalgorithms .*ssh-rsa" /tmp/ssh-config.txt
  grep -Eq "^pubkeyacceptedalgorithms .*ssh-dss" /tmp/ssh-config.txt
  grep -Eq "^kexalgorithms .*diffie-hellman-group14-sha1" /tmp/ssh-config.txt
  grep -Eq "^kexalgorithms .*diffie-hellman-group-exchange-sha1" /tmp/ssh-config.txt
  grep -Eq "^kexalgorithms .*diffie-hellman-group1-sha1" /tmp/ssh-config.txt
  grep -Eq "^ciphers .*aes128-cbc" /tmp/ssh-config.txt
  grep -Eq "^macs .*hmac-sha1" /tmp/ssh-config.txt
  grep -Eq "^requiredrsasize 1024$" /tmp/ssh-config.txt
'

printf 'Image check passed\n'
