#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# VERSION is the chart appVersion <mysql>-<chart>, e.g. 26.10.0-2.3.2
chart_version=${VERSION##*-}
server_version=${VERSION%-*}
helm repo add mysql-operator https://mysql.github.io/mysql-operator/ --force-update
rm -rf charts && mkdir -p charts
helm pull mysql-operator/mysql-operator --version "${chart_version}" -d charts/ --untar
helm pull mysql-operator/mysql-innodbcluster --version "${chart_version}" -d charts/ --untar

# server/router images are created by the operator from the cluster CR
mkdir -p images/shim
cat > images/shim/mysql <<EOF
container-registry.oracle.com/mysql/community-operator:${VERSION}
container-registry.oracle.com/mysql/community-server:${server_version}
container-registry.oracle.com/mysql/community-router:${server_version}
EOF
