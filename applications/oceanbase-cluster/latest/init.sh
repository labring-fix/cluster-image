#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

helm repo add ob-operator https://oceanbase.github.io/ob-operator/ --force-update
chart_version=$(helm search repo ob-operator/oceanbase-cluster --versions --devel | awk -v v="${VERSION#v}" '$2 ~ "^"v"-"{print $2}' | sort -V | tail -n1)
[ -n "${chart_version}" ] || { echo "no oceanbase-cluster chart for ${VERSION}"; exit 1; }
rm -rf charts && mkdir -p charts
helm pull ob-operator/oceanbase-cluster --version "${chart_version}" -d charts/ --untar

# observer/monitor images live in the OBCluster CR, not rendered templates
app_version=$(awk '/^appVersion:/{print $2}' charts/oceanbase-cluster/Chart.yaml)
agent_version=$(awk '/^obAgentVersion:/{print $2}' charts/oceanbase-cluster/values.yaml)
mkdir -p images/shim
cat > images/shim/oceanbase-clusterImage <<EOF
docker.io/oceanbase/oceanbase-cloud-native:${app_version}
docker.io/oceanbase/obagent:${agent_version}
EOF
