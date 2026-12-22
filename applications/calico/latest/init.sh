#!/bin/bash

set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1

declare -r ARCH=${1:-amd64}
declare -r NAME=${2:-$(basename "${PWD%/*}")}

inVERSION=${3:-$(basename "$PWD")}

if [[ $inVERSION =~ ^v[.0-9]+$ ]]; then
  declare -r VERSION=$inVERSION
else
  declare -r VERSION="v$inVERSION"
  declare -r XY_LATEST=true
  sed -i 's~ tigera-operator ~ kube-system ~g' Kubefile
fi

mkdir -p charts
cd charts && {
  # https://projectcalico.docs.tigera.io/release-notes/
  wget -qO- "https://github.com/projectcalico/$NAME/releases/download/$VERSION/tigera-operator-$VERSION.tgz" | tar -zx
  mv tigera-operator "$NAME"
  find . -type f -name "*.tmpl" -exec mv -v {} {}.bak \;
  yq e -n '.installation.calicoNetwork.nodeAddressAutodetectionV4.interface="bond.*|eth.*|en.*"' >"calico.values.yaml"

  tigeraOperator_default=$(yq .tigeraOperator.version "$NAME/values.yaml")
  if [[ "$XY_LATEST" == true ]]; then
    tigeraOperator_version=$(until git ls-remote --refs --sort="version:refname" --tags "https://github.com/tigera/operator.git" | cut -d/ -f3- | grep -E "^v[0-9.]+$"; do sleep 3; done | grep "${tigeraOperator_default%.*}" | tail -n 1)
  else
    tigeraOperator_version=$tigeraOperator_default
  fi
  tigeraOperator=$tigeraOperator_version yq '.tigeraOperator.version=strenv(tigeraOperator)' --inplace "$NAME/values.yaml"
  # tigera/operator v1.44+ 定义组件时 Image 只写裸名、Registry 留空，
  # 实际镜像为 quay.io/calico/<image>:<version>，operator 为 quay.io/tigera/operator。
  {
    wget -qO- "https://github.com/tigera/operator/raw/$tigeraOperator_version/pkg/components/calico.go" |
      awk -F\" '/Version:/{ver=$(NF-1)} /Image:/{printf("quay.io/calico/%s:%s\n",$(NF-1),ver)}'
    echo "quay.io/tigera/operator:$tigeraOperator_version"
  } |
    grep -v windows |
    grep -v fips |
    sort >"$NAME/Images"
  cd -
}

if [[ -s "charts/$NAME/Images" ]]; then
  mkdir -p images/shim
  cp "charts/$NAME/Images" "images/shim/${NAME}Images"
fi
