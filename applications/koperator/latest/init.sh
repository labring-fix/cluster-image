#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

function check_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "$1 is required, exiting the script"
    exit 1
  fi
}

function init(){
  # banzaicloud chart repo is gone and the project is archived;
  # take the chart from the official release source tarball
  rm -rf charts && mkdir -p charts
  wget -qO- https://github.com/banzaicloud/koperator/archive/refs/tags/${VERSION}.tar.gz | tar -zx koperator-${VERSION#v}/charts/kafka-operator
  mv koperator-${VERSION#v}/charts/kafka-operator charts/kafka-operator
  # kube-rbac-proxy moved from gcr.io/kubebuilder (tags gone) to quay.io/brancz
  grep -rl "gcr.io/kubebuilder/kube-rbac-proxy" charts/kafka-operator | xargs -r sed -i 's#gcr.io/kubebuilder/kube-rbac-proxy#quay.io/brancz/kube-rbac-proxy#g; s#v0.13.0#v0.18.0#g' 
  rm -rf koperator-${VERSION#v}
  echo "init success, next run sealos build"

  cat >charts/koperator.values.yaml <<EOF
prometheusMetrics:
  enabled: true
EOF
  mkdir -p crds
  wget -q -O crds/kafka-operator.crds.yaml https://github.com/banzaicloud/koperator/releases/download/${VERSION}/kafka-operator.crds.yaml
}

function main() {
  if [ $# -ne 3 ]; then
    echo "Usage: ./$0 <ARCH> <NAME> <VERSION>"
    exit 1
  else
    check_command helm
    init
  fi
}

main $@
