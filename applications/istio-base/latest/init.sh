#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

function check_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "$1 is required, exiting the script"
    exit 1
  fi
}

function init(){
  # istio helm repo (istio-release.storage.googleapis.com) is gone;
  # take the base chart from the official release source tarball
  rm -rf charts && mkdir -p charts
  wget -qO- https://github.com/istio/istio/archive/refs/tags/${VERSION#v}.tar.gz | tar -zx istio-${VERSION#v}/manifests/charts/base
  mv istio-${VERSION#v}/manifests/charts/base charts/base
  rm -rf istio-${VERSION#v}
  echo "init success, next run sealos build"
}

function main() {
  if [ $# -ne 3 ]; then
    echo "Usage: ./$0 <ARCH> <NAME> <VERSION>"
    exit 1
  else
    check_command helm
    init
  fi
}

main $@