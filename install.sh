#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

NO_PROMPT=0
START_NOW=0
PROD_MODE=0

for arg in "$@"; do
  case "$arg" in
    --no-prompt|-y) NO_PROMPT=1 ;;
    --start) START_NOW=1 ;;
    --prod) PROD_MODE=1 ;;
  esac
done

echo ""
echo "=========================================================="
echo "  Free AI Hub - Installazione Automatica Completa (Unix)"
echo "=========================================================="
echo "Cartella progetto: $SCRIPT_DIR"
echo ""

get_node_major() {
  if ! command -v node >/dev/null 2>&1; then
    echo "0"
    return
  fi
  node -v | sed -E 's/^v([0-9]+).*/\1/'
}

NODE_MAJOR="$(get_node_major)"
if [ "$NODE_MAJOR" -lt 20 ]; then
  echo "[1/6] Node.js >= 20 non rilevato (trovato: v$NODE_MAJOR). Tento installazione..."
  if [[ "$(uname -s)" == "Darwin" ]] && command -v brew >/dev/null 2>&1; then
    brew install node@22 || brew install node
  elif command -v apt-get >/dev/null 2>&1 && [ "$(id -u)" -eq 0 ]; then
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && apt-get install -y nodejs
  fi
  NODE_MAJOR="$(get_node_major)"
  if [ "$NODE_MAJOR" -lt 20 ]; then
    echo "[ERRORE] Installa Node.js >= 20 LTS da https://nodejs.org/ o tramite nvm/brew e riesegui ./install.sh"
    exit 1
  fi
fi

echo "[1/6] Node.js rilevato: $(node -v) | npm: $(npm -v)"

if [ -f "$SCRIPT_DIR/BACKUP_CHECKSUMS.sha256" ]; then
  echo "[2/6] Rilevato BACKUP_CHECKSUMS.sha256: verifica integrita bit-per-bit..."
  node "$SCRIPT_DIR/scripts/verify-backup.mjs"
else
  echo "[2/6] Nessun file checksum esterno da verificare (installazione standard)."
fi

if [ ! -f "$SCRIPT_DIR/.env" ]; then
  if [ -f "$SCRIPT_DIR/.env.example" ]; then
    cp "$SCRIPT_DIR/.env.example" "$SCRIPT_DIR/.env"
    echo "[3/6] Creato file .env da .env.example."
  else
    printf "PORT=3000\n" > "$SCRIPT_DIR/.env"
    echo "[3/6] Creato file .env predefinito (PORT=3000)."
  fi
else
  echo "[3/6] File .env esistente mantenuto intatto."
fi

mkdir -p "$SCRIPT_DIR/.free-ai-hub-data"
chmod 700 "$SCRIPT_DIR/.free-ai-hub-data" || true
echo "[4/6] Cartella dati .free-ai-hub-data pronta."

echo "[5/6] Installazione dipendenze npm..."
if ! npm install; then
  echo "[AVVISO] npm install fallito, riprovo con --legacy-peer-deps..."
  npm install --legacy-peer-deps
fi
echo "[5/6] Dipendenze npm installate."

echo "[6/6] Compilazione del portale (npm run build)..."
npm run build
chmod +x "$SCRIPT_DIR/install.sh" "$SCRIPT_DIR/start-local.sh" "$SCRIPT_DIR/scripts/verify-backup.mjs" || true
echo "[6/6] Build completata con successo."

echo ""
echo "=========================================================="
echo "  Installazione completata al 100%!"
echo "  Per avviare il portale usa: ./start-local.sh"
echo "=========================================================="
echo ""

if [ "$START_NOW" -eq 1 ]; then
  if [ "$PROD_MODE" -eq 1 ]; then
    exec "$SCRIPT_DIR/start-local.sh" --prod
  else
    exec "$SCRIPT_DIR/start-local.sh"
  fi
fi

if [ "$NO_PROMPT" -eq 0 ]; then
  read -r -p "Vuoi avviare Free AI Hub adesso? (s/N) " REPLY
  if [[ "$REPLY" =~ ^[sSyY]$ ]]; then
    if [ "$PROD_MODE" -eq 1 ]; then
      exec "$SCRIPT_DIR/start-local.sh" --prod
    else
      exec "$SCRIPT_DIR/start-local.sh"
    fi
  fi
fi
