#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

repo_url="https://charts.min.io/"
repo_name="minio/minio"
chart_name="minio"

function init(){
  values_file="charts/wordpress/values.yaml"
  rm -rf charts && mkdir -p charts
  helm repo add ${chart_name} ${repo_url}
  chart_version=$(helm search repo --versions --regexp "\v"${repo_name}"\v" |grep ${VERSION#v} | awk '{print $2}' | sort -rn | head -n1)
  helm pull ${repo_name} --version=${chart_version} -d charts --untar
  # quay.io/minio images removed; use bitnamilegacy archive + community silo client
  sed -i 's#repository: quay.io/minio/minio#repository: bitnamilegacy/minio#; s#tag: RELEASE.2024-12-18T13-15-44Z#tag: 2025.7.23-debian-12-r2#; s#repository: quay.io/minio/mc#repository: pgsty/silo#; s#tag: RELEASE.2024-11-21T17-21-54Z#tag: RELEASE.2026-09-03T13-18-01Z#' charts/minio/values.yaml
}

init
