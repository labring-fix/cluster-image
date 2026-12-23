#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

helm repo add netdata https://netdata.github.io/helmchart/ --force-update
chart_version=$(helm search repo netdata/netdata --versions | awk -v v="${VERSION}" '$3==v{print $2}' | sort -V | tail -n1)
[ -n "${chart_version}" ] || { echo "no netdata chart for app ${VERSION}"; exit 1; }
rm -rf charts && mkdir -p charts
helm pull netdata/netdata --version "${chart_version}" -d charts/ --untar
