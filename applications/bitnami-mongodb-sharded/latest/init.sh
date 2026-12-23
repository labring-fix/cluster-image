#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# VERSION is the MongoDB app version (e.g. 8.0.13, the last mongodb-sharded
# chart published); find the matching chart version.
# This chart still pins old bitnami/* tags that were removed from Docker Hub,
# so rewrite image repositories to the official bitnamilegacy archive.
# bitnamilegacy/mongodb-sharded is amd64-only, hence build_arch=amd64.
rm -rf charts
helm repo add bitnami https://charts.bitnami.com/bitnami --force-update 1>/dev/null
chart_version=$(helm search repo --versions --regexp '\vbitnami/mongodb-sharded\v' | awk -v v="${VERSION#v}" '$3==v{print $2}' | sort -V | tail -n1)
if [ -z "${chart_version}" ]; then
  echo "Error: app version ${VERSION} not found in bitnami/mongodb-sharded chart repo"
  exit 1
fi
echo "mongodb-sharded app ${VERSION} -> chart ${chart_version}"
helm pull bitnami/mongodb-sharded --version="${chart_version}" -d charts --untar
find charts -name values.yaml -exec sed -i 's#repository: bitnami/#repository: bitnamilegacy/#g; s#repository: docker.io/bitnami/#repository: bitnamilegacy/#g; s/allowInsecureImages: false/allowInsecureImages: true/g' {} +
echo "init success, next run sealos build"
