#!/bin/bash
set -ex

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

rm -rf charts
mkdir charts

# apecloud helm-charts GitHub releases no longer carry these charts;
# pull from the official apecloud helm repository
helm repo add apecloud https://apecloud.github.io/helm-charts --force-update 1>/dev/null
helm pull apecloud/kubeblocks --version="${VERSION#v}" -d charts --untar
addon_version=$(cat charts/kubeblocks/templates/addons/postgresql-addon.yaml | (grep "\"version\"" || true) | awk '{print $2}' | sed 's/"//g')
rm -rf charts/kubeblocks
if [ -n "$addon_version" ]; then
  helm pull apecloud/postgresql --version="$addon_version" -d charts --untar || helm pull apecloud/postgresql -d charts --untar
else
  helm pull apecloud/postgresql -d charts --untar
fi
