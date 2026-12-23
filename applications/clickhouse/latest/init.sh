#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# Altinity ClickHouse operator: official helm chart tarball attached to the
# GitHub release (tag release-<VERSION>).
rm -rf charts
mkdir -p charts
curl -fsSL "https://github.com/Altinity/clickhouse-operator/releases/download/release-${VERSION#v}/altinity-clickhouse-operator-${VERSION#v}.tgz" -o /tmp/altinity-clickhouse-operator.tgz
tar -xzf /tmp/altinity-clickhouse-operator.tgz -C charts
# Pin operator/metrics image tags explicitly (chart defaults to appVersion,
# an empty tag is invisible to image scanning).
yq e -i ".operator.image.tag=\"${VERSION#v}\" | .metrics.image.tag=\"${VERSION#v}\"" charts/altinity-clickhouse-operator/values.yaml
echo "init success, next run sealos build"
