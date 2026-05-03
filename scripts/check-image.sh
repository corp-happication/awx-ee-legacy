#!/bin/sh
set -eu

IMAGE_NAME="${IMAGE_NAME:-awx-ee-legacy}"
IMAGE_TAG="${IMAGE_TAG:-local}"

printf 'Checking %s:%s\n' "${IMAGE_NAME}" "${IMAGE_TAG}"

docker run --rm --entrypoint /bin/sh "${IMAGE_NAME}:${IMAGE_TAG}" -lc '
  test "$(id -u)" = "1000"
  test "$(update-crypto-policies --show)" = "LEGACY"
  ansible --version >/dev/null
'

printf 'Image check passed\n'
