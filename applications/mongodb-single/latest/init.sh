#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

sed -i "s#image: mongo:.*#image: mongo:${VERSION}#" manifests/mongo.yaml.tmpl
sed -i "s#image: mongo-express:.*#image: mongo-express:1.0.2#" manifests/mongo.yaml.tmpl
mkdir -p images/shim
cat > images/shim/mongodb-singleImage <<EOF
docker.io/library/mongo:${VERSION}
docker.io/library/mongo-express:1.0.2
EOF
