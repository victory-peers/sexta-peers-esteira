#!/usr/bin/env bash
set -euo pipefail

SHA="${1:?uso: deploy.sh <sha>}"

if [[ -z "${DEPLOY_TOKEN:-}" ]]; then
  echo "Erro: variável DEPLOY_TOKEN não definida" >&2
  exit 1
fi

echo "Notificando plataforma de deploy sobre a versão $SHA..."

if curl -sf -X POST https://sua-api-de-deploy.exemplo.com/deploy \
  -H "Authorization: Bearer $DEPLOY_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"sha\":\"$SHA\"}"; then
  echo "Plataforma de deploy notificada com sucesso"
else
  echo "Aviso: sua-api-de-deploy.exemplo.com é um placeholder e não existe de verdade — troque pela URL real da sua plataforma de deploy quando tiver uma. O deploy em si é validado pelo health check, não por esta chamada."
fi
