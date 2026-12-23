#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

function init(){
  # openebs.github.io/dynamic-nfs-provisioner is gone;
  # take the chart tarball from the official GitHub release
  rm -rf charts && mkdir -p charts
  helm fetch -d charts --untar https://github.com/openebs/dynamic-nfs-provisioner/releases/download/nfs-provisioner-${VERSION#v}/nfs-provisioner-${VERSION#v}.tgz
  rm -rf charts/nfs-provisioner-${VERSION#v}.tgz
}

init
