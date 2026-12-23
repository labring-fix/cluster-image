#!/bin/bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1

export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# ks-installer repo removed upstream; KubeSphere 4.x ks-core chart in main repo
rm -rf charts kubesphere-${VERSION#v}
mkdir -p charts
wget -qO- https://github.com/kubesphere/kubesphere/archive/refs/tags/v${VERSION#v}.tar.gz | tar -xz
cp -r kubesphere-${VERSION#v}/config/ks-core charts/
sed -i '/must be installed in/d' charts/ks-core/templates/kubesphere-config.yaml || true
rm -rf kubesphere-${VERSION#v}
cat >charts/ks-core.values.yaml<<EOF3
global:
  imageRegistry: docker.io
apiserver:
  image:
    repository: openksc/ks-apiserver
console:
  image:
    repository: openksc/ks-console
controller:
  image:
    repository: openksc/ks-controller-manager
kubectl:
  image:
    repository: openksc/kubectl
ksExtensionRepository:
  image:
    repository: openksc/ks-extensions-museum
    tag: v1.1.4
EOF3

cat <<EOF2 >"Kubefile"
FROM scratch
COPY charts charts
COPY registry registry
CMD ["helm upgrade --install -n kubesphere-system --create-namespace ks-core charts/ks-core"]
EOF2
