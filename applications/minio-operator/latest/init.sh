#!/bin/bash

set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1

export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

IMAGE_MC="pgsty/silo:RELEASE.2026-09-03T13-18-01Z"
IMAGE_MINIO="bitnamilegacy/minio:2025.7.23-debian-12-r2"

mkdir -p "opt/$NAME"
if [ -s install.sh ]; then
  mv install.sh "opt/$NAME"
fi
pushd "opt/$NAME" && {
  [ -s kubectl-minio ] || wget -qO kubectl-minio "https://github.com/minio/operator/releases/download/$VERSION/minio-operator_${VERSION#*v}_linux_$ARCH"
  if [ -s install.sh ]; then
    sed -i "s#IMAGE_MC#$IMAGE_MC#g;s#IMAGE_MINIO#$IMAGE_MINIO#g" install.sh
  fi
  chmod a+x ./*
}
popd

mkdir -p images/shim
pushd images/shim && {
  [ -s /tmp/kubectl-minio ] || wget -qO "/tmp/kubectl-minio" "https://github.com/minio/operator/releases/download/$VERSION/minio-operator_${VERSION#*v}_linux_amd64"
  chmod a+x /tmp/kubectl-minio
  {
    echo "$IMAGE_MC"
    #echo "$IMAGE_MINIO"
    /tmp/kubectl-minio tenant create -h | grep :RELEASE. | awk -F\" '{print $(NF-1)}'
    {
      /tmp/kubectl-minio init -o
    } | grep -E "image: .+:.+" | awk '{print $NF}'
  } | sed -e 's#quay.io/minio/minio:.*#bitnamilegacy/minio:2025.7.23-debian-12-r2#' -e 's#quay.io/minio/mc:.*#pgsty/silo:RELEASE.2026-09-03T13-18-01Z#' -e 's#docker.io/minio/minio:.*#bitnamilegacy/minio:2025.7.23-debian-12-r2#' -e 's#docker.io/minio/mc:.*#pgsty/silo:RELEASE.2026-09-03T13-18-01Z#' | sort | uniq >>"${NAME}Images"
}
popd

mkdir -p charts

mkdir -p manifests

while read -r d; do [[ -z "$(find "$d" -type f)" ]] && rm -r "$d"; done < <(find . -maxdepth 1 -mindepth 1 -type d)
cat <<EOF >"Kubefile"
FROM scratch
COPY . .
CMD ["bash -e opt/$NAME/install.sh"]
EOF
