#!/bin/bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

helm repo add bitnami https://charts.bitnami.com/bitnami
# Get the chart version from the app version
chart_version=`helm search repo --versions --regexp '\vbitnami/zookeeper\v' |grep ${VERSION#v} | awk '{print $2}' | sort -rn | head -n1`
helm pull bitnami/zookeeper --version=${chart_version} -d charts/ --untar
# bitnami images removed from Docker Hub; use official bitnamilegacy archive
find charts -name values.yaml -exec sed -i 's#repository: bitnami/#repository: bitnamilegacy/#g; s#repository: docker.io/bitnami/#repository: bitnamilegacy/#g' {} +
cat >charts/zookeeper.values.yaml<<EOF
global:
  security:
    allowInsecureImages: true
EOF
mkdir -p charts/ manifests/
helm template bitnami-zookeeper charts/zookeeper --set global.security.allowInsecureImages=true,zookeeper.enabled=true,kraft.enabled=false > manifests/zookeeper-template.yaml

cat <<EOF >"Kubefile"
FROM scratch
COPY charts charts
COPY registry registry
COPY install.sh install.sh
CMD ["bash install.sh"]
EOF
