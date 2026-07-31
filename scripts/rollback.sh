#!/usr/bin/env bash
set -euo pipefail

SHA="${1:?uso: rollback.sh <sha>}"

if [[ -z "${DEPLOY_TOKEN:-}" ]]; then
  echo "Erro: variável DEPLOY_TOKEN não definida" >&2
  exit 1
fi

echo "Disparando rollback para a versão $SHA..."

curl -sf -X POST https://sua-api-de-deploy.exemplo.com/rollback \
  -H "Authorization: Bearer $DEPLOY_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"sha\":\"$SHA\"}"

echo "Rollback disparado com sucesso"
