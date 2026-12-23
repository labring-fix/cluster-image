#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# apache/rocketmq-operator has had no formal release since 0.3.0 (2022-09);
# broker/nameserver images are the operator-specific 4.5.0 builds.
rm -rf manifests rocketmq-operator-${VERSION}
wget -qO- "https://github.com/apache/rocketmq-operator/archive/refs/tags/${VERSION}.tar.gz" | tar -xz
mkdir -p manifests
mv "rocketmq-operator-${VERSION}/deploy" manifests/deploy
mv "rocketmq-operator-${VERSION}/example" manifests/example
rm -rf "rocketmq-operator-${VERSION}"
# nfs-client-provisioner image (quay.io/external_storage) is gone; drop the storage example
rm -rf manifests/deploy/storage
