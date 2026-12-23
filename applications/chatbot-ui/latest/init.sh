#!/usr/bin/env bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# Upstream mckaywrigley/chatbot-ui has no GitHub releases and has not been
# updated since 2024-08; package.json version is 2.0.0 and the only official
# image is ghcr.io/mckaywrigley/chatbot-ui:main (amd64+arm64), referenced
# directly by manifests/chatbot-ui.yaml. Nothing to download here.
test -s manifests/chatbot-ui.yaml
echo "init success, next run sealos build"
