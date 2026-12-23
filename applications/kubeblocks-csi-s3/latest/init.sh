#!/bin/bash
set -ex

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

rm -rf charts
mkdir charts

helm repo add apecloud https://apecloud.github.io/helm-charts --force-update 1>/dev/null
helm pull apecloud/csi-s3 --version="${VERSION#v}" -d charts --untar
