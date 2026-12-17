#!/usr/bin/env bash
# Deploys the relay to Cloudflare Workers through the REST API.
# Auth: the Authorization header for api.cloudflare.com is added by the
# environment's network secret (or set CF_TOKEN to send it yourself).
set -euo pipefail
cd "$(dirname "$0")"
API=https://api.cloudflare.com/client/v4
AUTH=(); [ -n "${CF_TOKEN:-}" ] && AUTH=(-H "Authorization: Bearer $CF_TOKEN")
ACC=$(curl -fsS "${AUTH[@]}" "$API/accounts" | jq -r '.result[0].id')
echo "account: $ACC"
EXISTS=$(curl -sS "${AUTH[@]}" "$API/accounts/$ACC/workers/scripts/steel-duel/settings" | jq -r '.success')
if [ "$EXISTS" = "true" ]; then MIG='{"old_tag":"v1","new_tag":"v1"}'; else MIG='{"new_tag":"v1","new_sqlite_classes":["Room"]}'; fi
META=$(jq -nc --argjson mig "$MIG" '{main_module:"index.js",compatibility_date:"2025-06-01",bindings:[{type:"durable_object_namespace",name:"ROOMS",class_name:"Room"}],migrations:$mig}')
curl -fsS "${AUTH[@]}" -X PUT "$API/accounts/$ACC/workers/scripts/steel-duel" \
  -F "metadata=$META;type=application/json" \
  -F "index.js=@src/index.js;type=application/javascript+module" | jq '{success,errors}'
curl -fsS "${AUTH[@]}" -X POST "$API/accounts/$ACC/workers/scripts/steel-duel/subdomain" \
  -H 'content-type: application/json' -d '{"enabled":true,"previews_enabled":false}' | jq '{success,errors}'
SUB=$(curl -fsS "${AUTH[@]}" "$API/accounts/$ACC/workers/subdomain" | jq -r '.result.subdomain')
echo "relay: wss://steel-duel.$SUB.workers.dev"
