#!/usr/bin/env bash
set -euo pipefail
GHCR_USER="${GHCR_USER:?GHCR_USER(GitHub 아이디) 필요}"
GHCR_TOKEN="${GHCR_TOKEN:?GHCR_TOKEN(read:packages 권한 PAT) 필요}"

for NS in homeiot iot-service; do
  kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f -
  kubectl -n "$NS" create secret docker-registry ghcr-pull \
    --docker-server=ghcr.io --docker-username="$GHCR_USER" --docker-password="$GHCR_TOKEN" \
    --dry-run=client -o yaml | kubectl apply -f -
  echo "${NS}/ghcr-pull 적용 완료"
done
