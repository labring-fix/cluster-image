#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}
repo_url="https://downloads.apache.org/flink/flink-kubernetes-operator-${VERSION#v}/"
repo_name="flink-kubernetes-operator/flink-kubernetes-operator"
chart_name="flink-kubernetes-operator"
rm -rf charts && mkdir -p charts
helm repo add ${chart_name} ${repo_url} --force-update
chart_version=$(helm search repo --versions --regexp "\v${repo_name}\v" | grep -w ${VERSION#v} | awk '{print $2}' | sort -V | tail -n1)
helm pull ${repo_name} --version=${chart_version} -d charts --untar
