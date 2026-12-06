#!/bin/sh
set -eu

APISERVER=https://kubernetes.default.svc
SA_TOKEN=$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)
CA_CERT=/var/run/secrets/kubernetes.io/serviceaccount/ca.crt
K8S_NAMESPACE=$(cat /var/run/secrets/kubernetes.io/serviceaccount/namespace)

HTTP_STATUS=$(curl -sk -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer ${SA_TOKEN}" \
  --cacert "${CA_CERT}" \
  "${APISERVER}/api/v1/namespaces/${K8S_NAMESPACE}/secrets/ziti-operator-credential")
if [ "${HTTP_STATUS}" = "200" ]; then
  echo "Secret ziti-operator-credential already exists, skipping."
  exit 0
fi

USER_B64=$(printf '%s' "${ADMIN_USER}" | base64 | tr -d '\n')
PASS_B64=$(printf '%s' "${ADMIN_PASS}" | base64 | tr -d '\n')

curl -sfk -X POST \
  -H "Authorization: Bearer ${SA_TOKEN}" \
  -H "Content-Type: application/json" \
  --cacert "${CA_CERT}" \
  "${APISERVER}/api/v1/namespaces/${K8S_NAMESPACE}/secrets" \
  -d "{
    \"apiVersion\": \"v1\",
    \"kind\": \"Secret\",
    \"metadata\": {
      \"name\": \"ziti-operator-credential\",
      \"namespace\": \"${K8S_NAMESPACE}\"
    },
    \"type\": \"Opaque\",
    \"data\": {
      \"username\": \"${USER_B64}\",
      \"password\": \"${PASS_B64}\"
    }
  }" >/dev/null
echo "Secret ziti-operator-credential created."
