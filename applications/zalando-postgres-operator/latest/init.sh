#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

rm -rf charts manifests "postgres-operator-${VERSION#v}"
wget -qO- "https://github.com/zalando/postgres-operator/archive/refs/tags/${VERSION}.tar.gz" | tar -xz
mkdir -p charts manifests
mv "postgres-operator-${VERSION#v}/charts/postgres-operator" charts/postgres-operator
cp "postgres-operator-${VERSION#v}/manifests/minimal-postgres-manifest.yaml" manifests/
rm -rf "postgres-operator-${VERSION#v}"
# operator image moved from docker.io to ghcr.io (docker.io/zalando tags removed)
sed -i "s#repository: zalando/postgres-operator#repository: ghcr.io/zalando/postgres-operator#" charts/postgres-operator/values.yaml
mkdir -p images/shim
{
  echo "ghcr.io/zalando/postgres-operator:${VERSION}"
  grep -E "docker_image:|logical_backup_docker_image:|connection_pooler_image:" charts/postgres-operator/values.yaml | awk '{print $2}' | tr -d '"'
} > images/shim/images.txt
