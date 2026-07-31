# ADR 0001 — Redesenho da esteira de CI/CD do LogiTrack

## Contexto

A pipeline herdada fazia deploy direto em produção sem testes bloqueantes,
vazava o token de deploy em log, disparava para qualquer branch/arquivo e
não tinha rollback nem sinal claro de sucesso/falha — como descrito no
[cenário](../scenario.md).

## Decisões

**Jobs separados com `needs` em cadeia** (`test` → `build` → `deploy`).
Cada job só roda se o anterior passou; se `npm test` falhar, `build` e
`deploy` são pulados automaticamente. Isso resolve confiabilidade sem
precisar de lógica extra — é o comportamento padrão do GitHub Actions.

**Token de deploy só como `secrets.DEPLOY_TOKEN`**, injetado via `env:` de
step (nunca em bloco global), consumido por `scripts/deploy.sh` e
`scripts/rollback.sh` via `curl -H "Authorization: Bearer $DEPLOY_TOKEN"`.
O valor nunca é passado para `echo` — o mascaramento do Actions é reforço,
não a defesa principal.

**Trigger restrito**: `push` só na branch `main` e só quando `app/**` ou o
próprio workflow mudam, mais `workflow_dispatch` para execução manual.
Evita disparo em branches de feature ou por mudanças irrelevantes (docs,
por exemplo).

**Rollback em dois caminhos**: automático, quando o health check
pós-deploy falha (usa `github.event.before`, o commit anterior ao push); e
manual, via `workflow_dispatch` com input `rollback_sha`, que pula
`test`/`build`/`deploy` e reimplanta o SHA indicado. O manual existe
especificamente para a demonstração ao vivo — dá controle total sobre
*quando* e *o quê* reverter, sem precisar quebrar produção de propósito
pra provar que funciona.

**Visibilidade via Job Summary + badge**: cada execução de `deploy` e
`rollback` escreve um resumo (`$GITHUB_STEP_SUMMARY`) com resultado e SHA
envolvido, visível direto na aba Actions sem abrir logs. O README tem um
badge de status do workflow para checagem em um olhar.

## Alternativas consideradas

- **Notificação externa (Slack/e-mail)**: descartada por exigir um
  credential/webhook adicional para um hackathon — Job Summary já cobre
  "saber sem adivinhar" com zero infraestrutura extra.
- **Rollback só automático**: descartado porque não dá controle para
  demonstrar o cenário de falha ao vivo sob demanda.
