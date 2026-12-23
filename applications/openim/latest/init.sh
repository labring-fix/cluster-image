#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# official k8s manifests from the release source tarball
rm -rf manifests open-im-server-* && mkdir -p manifests
wget -qO- "https://github.com/openimsdk/open-im-server/archive/refs/tags/${VERSION}.tar.gz" | tar -xz
cp open-im-server-*/deployments/deploy/*.yml manifests/
rm -rf open-im-server-*
sed -i "s#\(image: openim/[^:]*\):v[0-9.]*#\1:${VERSION}#g" manifests/*.yml
sed -i 's#namespace: default#namespace: openim-system#g' manifests/*.yml
# minio/minio was removed from Docker Hub; pgsty/silo is the drop-in fork
sed -i 's#image: minio/minio:.*#image: pgsty/silo:RELEASE.2026-12-16T00-00-00Z#' manifests/*.yml
