#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# Official chart repo is per release series: .../kubernetes-helm/<major.minor>
SERIES=$(echo "${VERSION#v}" | cut -d. -f1,2)
helm repo add zabbix "https://cdn.zabbix.com/zabbix/integrations/kubernetes-helm/${SERIES}" --force-update
rm -rf charts
helm pull zabbix/zabbix-helm-chart -d charts --untar
helm dependency update charts/zabbix-helm-chart
