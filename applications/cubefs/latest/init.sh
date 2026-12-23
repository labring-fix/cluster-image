#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# Chart from cubefs/cubefs-helm (master). VERSION is the newest CubeFS
# release with published Docker images (v3.6.0 has none on Docker Hub yet);
# cfs-csi-driver is amd64-only, hence build_arch=amd64. blobstore images
# stopped at v3.4.0, so pin that instead of the chart default.
rm -rf charts cubefs-helm
git clone --depth=1 https://github.com/cubefs/cubefs-helm.git
mkdir -p charts
cp -r cubefs-helm/cubefs charts/
rm -rf cubefs-helm
sed -i \
  -e "s#server: cubefs/cfs-server:.*#server: cubefs/cfs-server:${VERSION}#" \
  -e "s#client: cubefs/cfs-client:.*#client: cubefs/cfs-client:${VERSION}#" \
  -e "s#csi_driver: cubefs/cfs-csi-driver:.*#csi_driver: cubefs/cfs-csi-driver:${VERSION}#" \
  -e "s#blobstore: cubefs/blobstore:.*#blobstore: cubefs/blobstore:v3.4.0#" \
  charts/cubefs/values.yaml
# Upstream chart typo: .Value.master instead of .Values.master breaks rendering.
sed -i 's/\.Value\./.Values./g' charts/cubefs/templates/*.yaml
cat > charts/cubefs.values.yaml <<EOF
metanode:
  metanode:
    total_mem: 4294967296
  resources:
    enabled: false
EOF
echo "init success, next run sealos build"
