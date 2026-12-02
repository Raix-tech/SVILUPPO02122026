#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PROD_MODE=0
for arg in "$@"; do
  case "$arg" in
    --prod) PROD_MODE=1 ;;
  esac
done

if [ ! -d "$SCRIPT_DIR/node_modules" ]; then
  echo "[INFO] Dipendenze non installate: avvio installazione automatica..."
  "$SCRIPT_DIR/install.sh" --no-prompt
fi

PORT=3000
if [ -f "$SCRIPT_DIR/.env" ]; then
  ENV_PORT="$(grep -E '^[[:space:]]*PORT=' "$SCRIPT_DIR/.env" | tail -n 1 | cut -d'=' -f2 | tr -d '[:space:]' || true)"
  if [[ "$ENV_PORT" =~ ^[0-9]+$ ]]; then
    PORT="$ENV_PORT"
  fi
fi

URL="http://localhost:${PORT}"
HEALTH_URL="http://127.0.0.1:${PORT}/api/bootstrap"

echo ""
echo "=========================================================="
echo "  Avvio Free AI Hub in locale (${URL})"
echo "  Premi CTRL+C per fermare il server."
echo "=========================================================="
echo ""

(
  for _ in $(seq 1 60); do
    sleep 0.5
    if command -v curl >/dev/null 2>&1 && curl -fsS "$HEALTH_URL" >/dev/null 2>&1; then
      if command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$URL" >/dev/null 2>&1 || true
      elif command -v open >/dev/null 2>&1; then
        open "$URL" >/dev/null 2>&1 || true
      fi
      break
    fi
  done
) &

if [ "$PROD_MODE" -eq 1 ]; then
  if [ ! -f "$SCRIPT_DIR/dist/index.html" ]; then
    npm run build
  fi
  export NODE_ENV=production
  export PORT="$PORT"
  exec npm run start
else
  export PORT="$PORT"
  exec npm run dev
fi
