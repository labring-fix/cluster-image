#!/usr/bin/env bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1

NAME=${NAME:-"skywalking"}
NAMESPACE=${NAMESPACE:-"skywalking"}
HELM_OPTS=${HELM_OPTS:-""}

helm upgrade -i ${NAME} ./charts/skywalking -n ${NAMESPACE} --create-namespace ${HELM_OPTS}
