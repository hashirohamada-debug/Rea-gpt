#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail() {
  printf 'REA Android: %s\n' "$*" >&2
  exit 1
}

command -v node >/dev/null 2>&1 || fail "Node.js não encontrado. Instale-o no Termux."
command -v npm >/dev/null 2>&1 || fail "npm não encontrado. Instale Node.js LTS no Termux."

node <<'NODE'
const [major, minor, patch] = process.versions.node.split(".").map(Number);
const atLeast = (a, b, c) =>
  major > a || (major === a && (minor > b || (minor === b && patch >= c)));
const supported =
  (major === 22 && atLeast(22, 23, 4)) ||
  (major === 24 && atLeast(24, 22, 1)) ||
  atLeast(26, 12, 1);
if (!supported) {
  console.error(
    `Node.js ${process.versions.node} não atende ao requisito do REA. Use 22.23.4+, 24.22.1+ ou 26.12.1+.`,
  );
  process.exit(1);
}
NODE

install_deps() {
  npm ci
}

build_termux() {
  install_deps
  npm run build:termux
}

case "${1:-help}" in
  setup)
    build_termux
    printf '\nConfiguração concluída. Teste com: bash android/rea-termux.sh help\n'
    ;;
  build)
    npm run build:termux
    ;;
  cli)
    shift
    exec node scripts/rea.mjs "$@"
    ;;
  mcp-stdio)
    shift
    exec node scripts/rea.mjs mcp "$@"
    ;;
  mcp-http)
    shift
    PORT="${REA_MCP_PORT:-8765}"
    exec node scripts/rea.mjs mcp --http --host 127.0.0.1 --port "$PORT" "$@"
    ;;
  help|--help|-h)
    cat <<'HELP'
REA-GPT para Android / Termux

Comandos:
  bash android/rea-termux.sh setup       Instala dependências e compila para Termux
  bash android/rea-termux.sh build       Recompila usando o alvo Termux
  bash android/rea-termux.sh cli ...     Executa um comando da CLI REA
  bash android/rea-termux.sh mcp-stdio   Inicia o servidor MCP por stdio
  bash android/rea-termux.sh mcp-http    Inicia MCP HTTP somente em 127.0.0.1

Porta HTTP local padrão: 8765 (altere com REA_MCP_PORT).
O modo HTTP permanece local; não exponha essa porta publicamente sem uma camada
de autenticação e proteção de rede.
HELP
    ;;
  *)
    fail "Comando desconhecido: $1. Use 'bash android/rea-termux.sh help'."
    ;;
esac
