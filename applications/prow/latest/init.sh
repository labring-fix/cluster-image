#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# Prow moved from kubernetes/test-infra to kubernetes-sigs/prow; starter-s3.yaml
# pins the prow image tag, VERSION must match it (v20240802-66b115076).
mkdir -p manifests
curl -sL -o manifests/starter-s3.yaml https://raw.githubusercontent.com/kubernetes-sigs/prow/main/config/prow/cluster/starter/starter-s3.yaml
# minio/minio was removed from Docker Hub; pgsty/silo is the maintained MinIO fork with the same CLI
sed -i 's#image: minio/minio:latest#image: pgsty/silo:RELEASE.2026-12-16T00-00-00Z#' manifests/starter-s3.yaml
