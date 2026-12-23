#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# This app patches the kube-system coredns ConfigMap for the sealos registry
# domain (manifests/coredns.sh); VERSION tracks the upstream CoreDNS release
# and its official image is embedded via the shim list for offline use.
mkdir -p images/shim
echo "registry.k8s.io/coredns/coredns:${VERSION}" > images/shim/corednsImages
echo "init success, next run sealos build"
