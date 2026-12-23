#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

helm repo add percona https://percona.github.io/percona-helm-charts/ --force-update
rm -rf charts
helm pull percona/psmdb-operator --version=${VERSION#v} -d charts --untar
