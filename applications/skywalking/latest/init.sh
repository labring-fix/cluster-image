#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# Chart lives in apache/skywalking-helm; pin chart v5.0.0 for SkyWalking 11.1.0
# (oap tag = VERSION, ui tag = horizon-1.1.0, storage = ECK-managed Elasticsearch).
CHART_VERSION=${CHART_VERSION:-v5.0.0}
UI_TAG=${UI_TAG:-horizon-1.1.0}
rm -rf charts "skywalking-helm-${CHART_VERSION#v}"
wget -qO- "https://github.com/apache/skywalking-helm/archive/refs/tags/${CHART_VERSION}.tar.gz" | tar -xz
mkdir -p charts
mv "skywalking-helm-${CHART_VERSION#v}/chart/skywalking" charts/skywalking
rm -rf "skywalking-helm-${CHART_VERSION#v}"
# postgresql (bitnami archive) and banyandb deps are disabled by default; drop them
# so dependency update only fetches the ECK charts that are actually used.
yq e -i 'del(.dependencies[] | select(.name == "postgresql" or .name == "banyandb"))' charts/skywalking/Chart.yaml
yq e -i ".oap.image.tag = \"${VERSION}\" | .ui.image.tag = \"${UI_TAG}\" | .oap.storageType = \"elasticsearch\"" charts/skywalking/values.yaml
helm dependency update charts/skywalking
mkdir -p images/shim
cat > images/shim/images.txt <<EOF
skywalking.docker.scarf.sh/apache/skywalking-oap-server:${VERSION}
skywalking.docker.scarf.sh/apache/skywalking-ui:${UI_TAG}
busybox:1.30
docker.elastic.co/elasticsearch/elasticsearch:8.18.8
docker.elastic.co/eck/eck-operator:3.3.1
EOF
