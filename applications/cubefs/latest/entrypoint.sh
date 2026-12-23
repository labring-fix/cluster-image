#!/usr/bin/env bash
set -e

NAME=${NAME:-"cubefs"}
NAMESPACE=${NAMESPACE:-"cubefs"}
CHARTS=${CHARTS:-"./charts/cubefs"}

helm upgrade -i "${NAME}" "${CHARTS}" -n "${NAMESPACE}" --create-namespace \
  -f ./charts/cubefs.values.yaml ${HELM_OPTS:-}
