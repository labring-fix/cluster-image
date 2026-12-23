#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# Official rendered deployment manifest from the release tag.
rm -rf manifests
mkdir -p manifests
curl -fsSL "https://raw.githubusercontent.com/projectcontour/contour/${VERSION}/examples/render/contour.yaml" -o manifests/contour.yaml
grep -q "ghcr.io/projectcontour/contour:${VERSION}" manifests/contour.yaml
echo "init success, next run sealos build"
