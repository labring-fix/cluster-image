#!/bin/bash
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

rm -rf charts && mkdir -p charts
helm repo add koderover-chart https://koderover.tencentcloudcr.com/chartrepo/chart
chart_version=`helm search repo --versions --regexp '\vkoderover-chart/zadig\v' |grep ${VERSION#v} | awk '{print $2}' | sort -rn | head -n1`
helm pull koderover-chart/zadig --version=${chart_version} -d charts/ --untar

mkdir -p images/shim/

helm template xx charts/zadig | grep -E 'image: ' | awk '{print $NF}' | tr -d '"' | grep -E '[/:]' | sort -u > images/shim/images1
helm template xx charts/zadig | grep -E 'image: ' | awk '{print $NF}' | tr -d '"' | grep -E '[/:]' | sort -u > images/shim/images2
echo "koderover.tencentcloudcr.com/koderover-public/build-base:focal" >  images/shim/images4

mkdir -p opt
mv charts/zadig opt/zadig
rmdir charts 2>/dev/null || true
sed -i 's#COPY charts charts#COPY opt opt#' Kubefile
sed -i 's#charts/zadig#opt/zadig#' install.sh
