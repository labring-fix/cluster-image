#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# kubectl-linstor plugin, latest release
rm -rf opt && mkdir -p opt
linstor_version=$(curl -sL "https://api.github.com/repos/piraeusdatastore/kubectl-linstor/releases/latest" | grep '"tag_name"' | awk -F'"' '{print $4}')
wget -qO- "https://github.com/piraeusdatastore/kubectl-linstor/releases/download/${linstor_version}/kubectl-linstor_${linstor_version}_linux_${ARCH}.tar.gz" | tar -zx kubectl-linstor
mv kubectl-linstor opt/

# operator chart from the release tag tarball
rm -rf chart
wget -qO- "https://github.com/piraeusdatastore/piraeus-operator/archive/refs/tags/${VERSION}.tar.gz" | tar -xz
mv "piraeus-operator-${VERSION#v}/charts" ./chart
rm -rf "piraeus-operator-${VERSION#v}"

# gcr.io/kubebuilder kube-rbac-proxy tags were removed; use quay.io/brancz
sed -i 's#repository: gcr.io/kubebuilder/kube-rbac-proxy#repository: quay.io/brancz/kube-rbac-proxy#' chart/piraeus/values.yaml
sed -i 's#tag: v0.13.1#tag: v0.18.0#' chart/piraeus/values.yaml

# component images are only listed in the chart image-config ConfigMap; collect them for sealos
mkdir -p images/shim
python3 - > images/shim/images.txt <<'PYEOF2'
import os, re
print("quay.io/piraeusdatastore/piraeus-operator:" + os.environ["VERSION"])
print("quay.io/brancz/kube-rbac-proxy:v0.18.0")
base, tag, seen = None, None, set()
for line in open("chart/piraeus/templates/config.yaml"):
    s = line.strip()
    m = re.match(r"base:\s*(\S+)", s)
    if m: base = m.group(1); continue
    m = re.match(r"tag:\s*(\S+)", s)
    if m: tag = m.group(1); continue
    m = re.match(r"image:\s*([a-z0-9][a-z0-9-]*)\s*(#.*)?$", s)
    if m and base and tag:
        img = f"{base}/{m.group(1)}:{tag}"
        if img not in seen:
            seen.add(img); print(img)
PYEOF2
