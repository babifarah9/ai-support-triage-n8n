#!/usr/bin/env bash
set -euo pipefail
URL="${1:-http://localhost:5678/webhook/support-triage-intake}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
command -v jq >/dev/null || { echo 'jq is required (brew install jq)'; exit 1; }
jq -c '.[]' "$SCRIPT_DIR/sample_requests.json" | while IFS= read -r request; do
  printf 'Sending %s ...\n' "$(printf '%s' "$request" | jq -r '.message_id')"
  curl --fail-with-body -sS -X POST "$URL" -H 'Content-Type: application/json' -d "$request"
  printf '\n'
done
