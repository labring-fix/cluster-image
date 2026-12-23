#!/usr/bin/env bash
set -e
cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1

NAME=${NAME:-"zabbix-agent"}
NAMESPACE=${NAMESPACE:-"zabbix-monitoring"}
CHARTS=${CHARTS:-"./charts/zabbix-helm-chart"}
HELM_OPTS=${HELM_OPTS:-""}

helm upgrade -i ${NAME} ${CHARTS} -n ${NAMESPACE} --create-namespace ${HELM_OPTS}
