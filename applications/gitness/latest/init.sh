#!/bin/bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1
export readonly ARCH=${1:-amd64}
export readonly NAME=${2:-$(basename "${PWD%/*}")}
export readonly VERSION=${3:-$(basename "$PWD")}

# upstream repo no longer ships a helm chart; minimal chart around official image
rm -rf charts
mkdir -p charts/gitness/templates
cat >charts/gitness/Chart.yaml<<EOF2
apiVersion: v2
name: gitness
version: ${VERSION#v}
appVersion: ${VERSION#v}
EOF2
cat >charts/gitness/values.yaml<<EOF2
image:
  repository: harness/gitness
  tag: latest
service:
  type: NodePort
  port: 3000
env:
  GITNESS_USER_SIGNUP_ENABLED: "false"
EOF2
cat >charts/gitness/templates/deployment.yaml<<'EOF2'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: gitness
spec:
  replicas: 1
  selector:
    matchLabels:
      app: gitness
  template:
    metadata:
      labels:
        app: gitness
    spec:
      containers:
        - name: gitness
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          ports:
            - containerPort: 3000
            - containerPort: 3022
          env:
            - name: GITNESS_USER_SIGNUP_ENABLED
              value: {{ .Values.env.GITNESS_USER_SIGNUP_ENABLED | quote }}
          volumeMounts:
            - name: data
              mountPath: /data
      volumes:
        - name: data
          emptyDir: {}
EOF2
cat >charts/gitness/templates/service.yaml<<'EOF2'
apiVersion: v1
kind: Service
metadata:
  name: gitness
spec:
  type: {{ .Values.service.type }}
  selector:
    app: gitness
  ports:
    - name: http
      port: {{ .Values.service.port }}
      targetPort: 3000
EOF2
