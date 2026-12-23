#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# VERSION is the Percona XtraDB Cluster image tag (e.g. 8.4.8-8.1);
# chart versions that ship it:
OPERATOR_CHART_VERSION=1.20.1
DB_CHART_VERSION=1.20.0
helm repo add percona https://percona.github.io/percona-helm-charts/ --force-update
rm -rf charts && mkdir -p charts
helm pull percona/pxc-operator --version "${OPERATOR_CHART_VERSION}" -d charts/ --untar
helm pull percona/pxc-db --version "${DB_CHART_VERSION}" -d charts/ --untar
grep -q "tag: ${VERSION}$" charts/pxc-db/values.yaml || { echo "pxc-db chart does not ship PXC ${VERSION}"; exit 1; }

mkdir -p images/shim
cat > images/shim/pxcImages <<EOF
percona/percona-xtradb-cluster-operator:1.20.0
percona/percona-xtradb-cluster:${VERSION}
percona/haproxy:2.8.18-1
percona/fluentbit:5.0.6-1
percona/pmm-client:3.8.0
percona/percona-xtrabackup:8.4.0-5.1
EOF
