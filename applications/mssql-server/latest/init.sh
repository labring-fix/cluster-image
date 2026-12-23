#!/bin/bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# local chart, image is mcr.microsoft.com/mssql/server:<VERSION> (amd64 only)
sed -i "s#tag: \".*\"#tag: \"${VERSION}\"#" charts/mssql-server/values.yaml
sed -i "s#^appVersion:.*#appVersion: \"${VERSION}\"#" charts/mssql-server/Chart.yaml
