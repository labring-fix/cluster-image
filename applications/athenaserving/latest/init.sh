#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# Upstream is dead: iflytek/Athena_deploy last pushed 2022-08 (chart
# appVersion 2.0.0rc1, the final release) and every public.ecr.aws/iflytek-open
# image it references has been deleted (NAME_UNKNOWN). The only surviving
# copy of those images is the embedded registry of the original sealos image
# docker.io/labring/athenaserving:v2.0.0rc1 (amd64), so extract that registry
# and ship it with the chart unchanged (image names must match the blobs).
rm -rf athenaserving registry Athena_deploy
git clone --depth=1 https://github.com/iflytek/Athena_deploy.git
cp -r Athena_deploy/chart/athenaserving ./athenaserving
rm -rf Athena_deploy

token=$(curl -fsSL 'https://auth.docker.io/token?service=registry.docker.io&scope=repository:labring/athenaserving:pull' | python3 -c 'import sys,json;print(json.load(sys.stdin)["token"])')
layer=$(curl -fsSL -H "Authorization: Bearer ${token}" \
  -H 'Accept: application/vnd.oci.image.index.v1+json,application/vnd.docker.distribution.manifest.list.v2+json' \
  https://registry-1.docker.io/v2/labring/athenaserving/manifests/v2.0.0rc1 \
  | python3 -c 'import sys,json;print(json.load(sys.stdin)["manifests"][0]["digest"])')
blob=$(curl -fsSL -H "Authorization: Bearer ${token}" \
  -H 'Accept: application/vnd.oci.image.manifest.v1+json,application/vnd.docker.distribution.manifest.v2+json' \
  "https://registry-1.docker.io/v2/labring/athenaserving/manifests/${layer}" \
  | python3 -c 'import sys,json;print(json.load(sys.stdin)["layers"][0]["digest"])')
echo "extracting embedded registry from labring/athenaserving:v2.0.0rc1 layer ${blob}"
curl -fsSL -H "Authorization: Bearer ${token}" \
  "https://registry-1.docker.io/v2/labring/athenaserving/blobs/${blob}" \
  | tar -xz registry
test -d registry
du -sh registry
echo "init success, next run sealos build"
