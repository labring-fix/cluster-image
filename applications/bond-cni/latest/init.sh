#!/bin/bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

rm -rf bond-cni opt
if [[ "$VERSION" == "latest" ]];then
  git clone https://github.com/k8snetworkplumbingwg/bond-cni.git --depth=1
else
  git clone https://github.com/k8snetworkplumbingwg/bond-cni.git -b "${VERSION}" --depth=1
fi

mkdir -p bond-cni/gopath/src/github.com/Intel-Corp opt
ln -sfn $PWD/bond-cni bond-cni/gopath/src/github.com/Intel-Corp/bond-cni
GO111MODULE=off GOPATH=$PWD/bond-cni/gopath GOARCH=${ARCH} go build -o opt/bond github.com/Intel-Corp/bond-cni/bond
