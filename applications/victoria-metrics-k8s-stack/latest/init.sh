#!/usr/bin/env bash
set -ex

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}
export readonly APP_VERSION=${VERSION}

init_dir() {
    OPT_DIR="./opt"
    IMAGES_DIR="./images/shim"
    CHARTS_DIR="./charts"
    MANIFESTS_DIR="./manifests"

    rm -rf "${OPT_DIR}" "${IMAGES_DIR}" "${CHARTS_DIR}" "${MANIFESTS_DIR}"
    mkdir -p "${CHARTS_DIR}" "${IMAGES_DIR}"
}

command_check() {
    local command="$1"
    {
      $command >/dev/null 2>&1
    } || {
      echo "$1 is failed or does not exist, exiting the script"
      exit 1
    }
}

download_chart() {
    local HELM_REPO_URL="https://victoriametrics.github.io/helm-charts/"
    local HELM_REPO_NAME="vm"
    local HELM_CHART_NAME="victoria-metrics-k8s-stack"

    helm repo add "${HELM_REPO_NAME}" "${HELM_REPO_URL}" --force-update 1>/dev/null

    ALL_VERSIONS=$(helm search repo --versions --regexp "\v"${HELM_REPO_NAME}/${HELM_CHART_NAME}"\v" | awk '{print $3}' | grep -v VERSION)
    if ! echo "${ALL_VERSIONS}" | grep -qw "${APP_VERSION}"; then
        echo "Error: Exit, the provided version ${VERSION} does not exist in helm repo"
        exit 1
    fi

    # Find CHART VERSION through APP VERSION
    HELM_CHART_VERSION=$(helm search repo --versions --regexp "\v"${HELM_REPO_NAME}/${HELM_CHART_NAME}"\v" | grep "${APP_VERSION}" | awk '{print $2}' | sort -rn | head -n1)
    helm pull "${HELM_REPO_NAME}/${HELM_CHART_NAME}" --version="${HELM_CHART_VERSION}" -d "${CHARTS_DIR}" --untar
    cat >"${CHARTS_DIR}/victoria-metrics-k8s-stack.values.yaml"<<EOF
victoria-metrics-operator:
  crds:
    cleanup:
      image:
        tag: v1.34.0
EOF
}

generate_image() {
    operator_version=$(yq .appVersion charts/victoria-metrics-k8s-stack/charts/victoria-metrics-operator/Chart.yaml)

    wget -qO- https://github.com/VictoriaMetrics/operator/archive/refs/tags/${operator_version}.tar.gz | tar -zx
    config_file="operator-${operator_version#v}/internal/config/config.go"
    metrics_version=$(grep '"VM_METRICS_VERSION":' $config_file | cut -d'"' -f4)
    alertmanager_version=$(grep '"VM_ALERTMANAGER_VERSION":' $config_file | cut -d'"' -f4)
    rm -rf operator-${operator_version#v}

    echo "docker.io/prom/alertmanager:${alertmanager_version}" > images/shim/images.txt
    echo "docker.io/victoriametrics/vmagent:${metrics_version}" >> images/shim/images.txt
    echo "docker.io/victoriametrics/vmalert:${metrics_version}" >> images/shim/images.txt
    echo "docker.io/victoriametrics/victoria-metrics:${metrics_version}" >> images/shim/images.txt
    echo "docker.io/victoriametrics/operator:config-reloader-${operator_version}" >> images/shim/images.txt
}

main() {
    if [ $# -ne 3 ]; then
        echo "Usage: ./$0 <ARCH> <NAME> <VERSION>"
        exit 1
    else
        init_dir
#        command_check "helm --help"
#        command_check "yq --help"
        download_chart
        generate_image
    fi
}

main $@
