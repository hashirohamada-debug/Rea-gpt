#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="$HOME/.local/bin"
BIN="$BIN_DIR/tunnel-client"
PROFILE="rea-android"
VERSION="v0.0.23"
EXPECTED_ARM64_SHA="eb2613d8d6dbcfdb6ed1babf9e7cedb031a4294e9ebddeead74b59621a06787a"
EXPECTED_AMD64_SHA="efec9415c4a565f569d93cb535782428bf53d0ec9566afbb80a352e8525c192f"

fail() { printf 'REA Tunnel: %s\n' "$*" >&2; exit 1; }

install_client() {
  local arch platform archive expected tmp found
  arch="$(uname -m)"
  case "$arch" in
    aarch64|arm64) platform="linux-arm64"; expected="$EXPECTED_ARM64_SHA" ;;
    x86_64|amd64) platform="linux-amd64"; expected="$EXPECTED_AMD64_SHA" ;;
    *) fail "Arquitetura não suportada pelo instalador: $arch" ;;
  esac
  command -v curl >/dev/null 2>&1 || fail "Instale curl: pkg install curl"
  command -v unzip >/dev/null 2>&1 || fail "Instale unzip: pkg install unzip"
  command -v sha256sum >/dev/null 2>&1 || fail "Instale coreutils: pkg install coreutils"

  archive="tunnel-client-${VERSION}-${platform}.zip"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN
  printf 'Baixando tunnel-client oficial (%s)...\n' "$platform"
  curl -fL --retry 3 "https://github.com/openai/tunnel-client/releases/download/${VERSION}/${archive}" -o "$tmp/$archive"
  printf '%s  %s\n' "$expected" "$tmp/$archive" | sha256sum -c - || fail "Falha na verificação SHA-256."
  unzip -q "$tmp/$archive" -d "$tmp/unpacked"
  found="$(find "$tmp/unpacked" -type f -name tunnel-client -print -quit)"
  [ -n "$found" ] || fail "O executável tunnel-client não foi encontrado no pacote."
  mkdir -p "$BIN_DIR"
  install -m 755 "$found" "$BIN"
  "$BIN" --version
  printf '\nInstalação concluída: %s\n' "$BIN"
}

need_client() {
  [ -x "$BIN" ] || fail "Cliente não instalado. Execute: bash android/rea-openai-tunnel.sh install"
}

init_profile() {
  need_client
  printf 'Abra https://platform.openai.com/settings/organization/tunnels e crie um túnel associado ao workspace do ChatGPT.\n'
  read -r -p 'Cole aqui somente o Tunnel ID (tunnel_...): ' tunnel_id
  [[ "$tunnel_id" =~ ^tunnel_([a-z0-9]{32}|[a-z0-9]{4}_[a-z0-9]{32})$ ]] || fail "Tunnel ID inválido."
  "$BIN" init --sample sample_mcp_stdio_local --profile "$PROFILE" --tunnel-id "$tunnel_id" --mcp-command "node $ROOT/scripts/rea.mjs mcp"
  printf '\nPerfil criado. Agora execute: bash android/rea-openai-tunnel.sh run\n'
}

run_tunnel() {
  need_client
  [ -f "$ROOT/scripts/rea.mjs" ] || fail "Não encontrei o projeto REA em $ROOT."
  read -r -s -p 'Cole sua Runtime API key (não aparecerá na tela): ' CONTROL_PLANE_API_KEY
  printf '\n'
  [ -n "$CONTROL_PLANE_API_KEY" ] || fail "A chave não pode ficar vazia."
  export CONTROL_PLANE_API_KEY
  unset OPENAI_ADMIN_KEY
  cd "$ROOT"
  "$BIN" doctor --profile "$PROFILE" --explain
  exec "$BIN" run --profile "$PROFILE"
}

case "${1:-help}" in
  install) install_client ;;
  init) init_profile ;;
  run) run_tunnel ;;
  version) need_client; "$BIN" --version ;;
  help|--help|-h)
    cat <<'HELP'
REA + OpenAI Secure MCP Tunnel (Termux)

  bash android/rea-openai-tunnel.sh install  Baixa e verifica o cliente oficial ARM64/AMD64
  bash android/rea-openai-tunnel.sh init     Cria o perfil local usando seu Tunnel ID
  bash android/rea-openai-tunnel.sh run      Verifica e inicia o túnel; pede a Runtime API key sem exibi-la

O túnel encaminha o MCP stdio do REA por uma conexão HTTPS de saída.
Nenhuma porta do celular é publicada. A chave Runtime é mantida somente no
ambiente do processo e não é gravada neste script.

Pré-requisitos: REA compilado, dependências instaladas, Tunnel ID e Runtime API key
criados na plataforma OpenAI. Use uma chave Runtime com permissões Tunnels Read
+ Use; nunca use uma Admin API key como chave de execução.
HELP
    ;;
  *) fail "Comando desconhecido: $1" ;;
esac
