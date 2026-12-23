#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# cStor was removed in OpenEBS 4.x; 3.10.0 from the legacy chart repo is
# the last release shipping it (cstor subchart 3.6.0)
helm repo add openebs https://openebs.github.io/charts --force-update
rm -rf charts && mkdir -p charts
helm pull openebs/openebs --version "${VERSION#v}" -d charts/ --untar
yq e -i '.cstor.enabled=true' charts/openebs/values.yaml
# cleanup hook defaults to bitnami/kubectl:<kube-version>, long gone;
# pin the frozen legacy copy
yq e -i '.cleanup.image.repository="bitnamilegacy/kubectl" | .cleanup.image.tag="1.33.4"' charts/openebs/values.yaml
yq e -i '.cleanup.image.repository="bitnamilegacy/kubectl" | .cleanup.image.tag="1.33.4"' charts/openebs/charts/cstor/values.yaml

mkdir -p images/shim
cat > images/shim/openebsImages <<'EOF'
openebs/cstor-pool-manager:3.6.0
openebs/cstor-pool:3.6.0
openebs/m-exporter:3.6.0
openebs/cspc-operator:3.6.0
openebs/cstor-istgt:3.6.0
openebs/cstor-volume-manager:3.6.0
openebs/cvc-operator:3.6.0
openebs/cstor-csi-driver:3.6.0
openebs/cstor-webhook:3.6.0
registry.k8s.io/sig-storage/csi-resizer:v1.8.0
registry.k8s.io/sig-storage/csi-snapshotter:v6.2.2
registry.k8s.io/sig-storage/snapshot-controller:v6.2.2
registry.k8s.io/sig-storage/csi-attacher:v4.3.0
registry.k8s.io/sig-storage/csi-provisioner:v3.5.0
registry.k8s.io/sig-storage/csi-node-driver-registrar:v2.8.0
docker.io/bitnamilegacy/kubectl:1.33.4
EOF
