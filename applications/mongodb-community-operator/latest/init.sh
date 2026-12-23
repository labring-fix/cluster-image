#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

helm repo add mongodb https://mongodb.github.io/helm-charts --force-update
rm -rf charts && mkdir -p charts
helm pull mongodb/community-operator --version "${VERSION}" -d charts/ --untar
# sample replica set on a supported MongoDB version (chart default is 4.4.0)
sed -i 's/^  version: 4.4.0$/  version: 8.0.4/' charts/community-operator/values.yaml

# images referenced via env/CR, not rendered templates
mkdir -p images/shim
agent_version=$(awk '/^agent:/{f=1} f&&/version:/{print $2; exit}' charts/community-operator/values.yaml)
hook_version=$(awk '/^versionUpgradeHook:/{f=1} f&&/version:/{print $2; exit}' charts/community-operator/values.yaml)
probe_version=$(awk '/^readinessProbe:/{f=1} f&&/version:/{print $2; exit}' charts/community-operator/values.yaml)
cat > images/shim/mongodb-community-operatorImage <<EOF
quay.io/mongodb/mongodb-kubernetes-operator:${VERSION}
quay.io/mongodb/mongodb-agent-ubi:${agent_version}
quay.io/mongodb/mongodb-kubernetes-operator-version-upgrade-post-start-hook:${hook_version}
quay.io/mongodb/mongodb-kubernetes-readinessprobe:${probe_version}
docker.io/mongodb/mongodb-community-server:8.0.4-ubi8
EOF
