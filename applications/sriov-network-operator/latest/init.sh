#!/bin/bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

app_version=${VERSION#v}
rm -rf charts sriov-network-operator-${app_version} && mkdir -p charts
wget -qO- https://github.com/k8snetworkplumbingwg/sriov-network-operator/archive/refs/tags/v${app_version}.tar.gz | tar -xz
cp -r sriov-network-operator-${app_version}/deployment/sriov-network-operator-chart charts/sriov-network-operator
rm -rf sriov-network-operator-${app_version}
mkdir -p images/shim
grep -rh "ghcr.io/k8snetworkplumbingwg" charts/sriov-network-operator/values.yaml | awk '{print $2}' | tr -d '"' > images/shim/sriov-network-operator-Images || true
