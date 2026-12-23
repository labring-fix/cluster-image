#!/bin/bash
echo "build redis-exporter"
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
VERSION=${3:-latest}
sed -i "s#oliver006/redis_exporter:.*#oliver006/redis_exporter:${VERSION}#" manifests/redis-exporter.yaml
