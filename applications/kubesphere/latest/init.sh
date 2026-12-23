#!/bin/bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1

export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# ks-installer repo removed upstream; KubeSphere 4.x ships ks-core helm chart
rm -rf charts/
mkdir -p charts/
wget -qO- https://charts.kubesphere.io/main/ks-core-${VERSION#v}.tgz | tar -xz -C charts/

cat <<EOF2 >"Kubefile"
FROM scratch
COPY charts charts
COPY registry registry
CMD ["helm upgrade --install -n kubesphere-system --create-namespace ks-core charts/ks-core"]
EOF2
