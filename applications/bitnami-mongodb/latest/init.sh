#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# VERSION is the MongoDB app version (e.g. 9.0.9); find the matching chart.
# Current Bitnami charts reference bitnami/*:latest secure images, which are
# still published (amd64+arm64), so do NOT rewrite to bitnamilegacy here:
# the legacy archive only has old frozen tags and no mcp-mongodb image.
rm -rf charts
helm repo add bitnami https://charts.bitnami.com/bitnami --force-update 1>/dev/null
chart_version=$(helm search repo --versions --regexp '\vbitnami/mongodb\v' | awk -v v="${VERSION#v}" '$3==v{print $2}' | sort -V | tail -n1)
if [ -z "${chart_version}" ]; then
  echo "Error: app version ${VERSION} not found in bitnami/mongodb chart repo"
  exit 1
fi
echo "mongodb app ${VERSION} -> chart ${chart_version}"
helm pull bitnami/mongodb --version="${chart_version}" -d charts --untar
# Chart images use the floating latest tag; skip Bitnami image verification.
find charts -name values.yaml -exec sed -i 's/allowInsecureImages: false/allowInsecureImages: true/g' {} +
echo "init success, next run sealos build"
