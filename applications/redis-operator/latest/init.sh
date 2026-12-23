#!/bin/bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

helm repo add redis-operator https://spotahome.github.io/redis-operator
chart_version=`helm search repo --versions --regexp '\vredis-operator/redis-operator\v' |grep ${VERSION#v} | awk '{print $2}' | sort -rn | head -n1`
helm pull redis-operator/redis-operator --version=${chart_version} -d charts/ --untar

sed -i 's#quay.io/spotahome/redis-operator:v1.3.0#quay.io/spotahome/redis-operator:v1.3.0-rc1#g; s#tag: v1.3.0#tag: v1.3.0-rc1#g' charts/redis-operator/values.yaml || true
mkdir -p images/shim
wget https://raw.githubusercontent.com/spotahome/redis-operator/master/api/redisfailover/v1/defaults.go || echo 'defaultImage = "redis:7.4"' > defaults.go
redis_image_tag=$(cat defaults.go |grep defaultImage | awk -F "[\"\"]" '{print $2}' | awk -F: '{print $2}')
echo "docker.io/library/redis:${redis_image_tag}" > images/shim/redisImages
