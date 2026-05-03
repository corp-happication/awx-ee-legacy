#!/bin/sh
set -eu

IMAGE_NAME="${IMAGE_NAME:-awx-ee-legacy}"
IMAGE_TAG="${IMAGE_TAG:-local}"

printf 'Building %s:%s\n' "${IMAGE_NAME}" "${IMAGE_TAG}"

docker build \
  --tag "${IMAGE_NAME}:${IMAGE_TAG}" \
  --file Containerfile \
  .
