#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# velero-plugin-for-aws latest formal release at packaging time
PLUGIN_VERSION=${PLUGIN_VERSION:-v1.14.5}
rm -rf opt "velero-${VERSION}-linux-${ARCH}" "velero-${VERSION}-linux-${ARCH}.tar.gz"
mkdir -p opt
wget -q "https://github.com/vmware-tanzu/velero/releases/download/${VERSION}/velero-${VERSION}-linux-${ARCH}.tar.gz"
tar -zxf "velero-${VERSION}-linux-${ARCH}.tar.gz"
cp "velero-${VERSION}-linux-${ARCH}/velero" opt/
rm -rf "velero-${VERSION}-linux-${ARCH}" "velero-${VERSION}-linux-${ARCH}.tar.gz"
mkdir -p images/shim
cat > images/shim/images.txt <<EOF
velero/velero:${VERSION}
velero/velero-plugin-for-aws:${PLUGIN_VERSION}
EOF
