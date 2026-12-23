#!/bin/bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# bitnami kubeapps images removed; use official vmware-tanzu chart (kubeapps/* images)
rm -rf charts kubeapps-${VERSION#v}
mkdir -p charts
wget -qO- https://github.com/vmware-tanzu/kubeapps/archive/refs/tags/v${VERSION#v}.tar.gz | tar -xz
cp -r kubeapps-${VERSION#v}/chart/kubeapps charts/
rm -rf kubeapps-${VERSION#v}
helm dependency build charts/kubeapps || true
find charts -name values.yaml -exec sed -i 's#repository: bitnami/#repository: bitnamilegacy/#g; s#repository: docker.io/bitnami/#repository: bitnamilegacy/#g; s#registry: docker.io/bitnami#registry: docker.io/bitnamilegacy#g; s#registry: bitnami#registry: bitnamilegacy#g' {} +
cat >charts/kubeapps.values.yaml<<EOF2
global:
  security:
    allowInsecureImages: true
postgresql:
  image:
    registry: docker.io
    repository: bitnamilegacy/postgresql
EOF2
