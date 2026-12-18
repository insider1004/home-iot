#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f deploy/local.env ] || { echo "deploy/local.env 가 없습니다. cp deploy/local.env.example deploy/local.env 후 값 수정"; exit 1; }
set -a; . deploy/local.env; set +a
[ -f secrets/jwt-private.pem ] || bash scripts/gen-jwt-keys.sh

for NS in homeiot iot-service; do
  kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f -
  kubectl -n "$NS" create secret generic homeiot-secrets \
    --from-literal=DB_USER="$DB_USER" --from-literal=DB_PASSWORD="$DB_PASSWORD" \
    --from-literal=MQTT_USERNAME="$MQTT_USERNAME" --from-literal=MQTT_PASSWORD="$MQTT_PASSWORD" \
    --dry-run=client -o yaml | kubectl apply -f -
done

# JWT 개인키는 토큰 발급 주체인 auth-service가 위치한 iot-service에만 생성
kubectl -n iot-service create secret generic homeiot-jwt \
  --from-file=jwt-private.pem=secrets/jwt-private.pem \
  --dry-run=client -o yaml | kubectl apply -f -

echo "homeiot 및 iot-service Secret 적용 완료"
