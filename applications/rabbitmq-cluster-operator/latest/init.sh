#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

mkdir -p manifests
curl -sL -o manifests/cluster-operator.yml "https://github.com/rabbitmq/cluster-operator/releases/download/v${VERSION}/cluster-operator.yml"
