#!/usr/bin/env bash

# =============================================================================
# run-claude.sh
# Tugasnya: Launch Claude atau aichat sesuai ketersediaan API key.
#
# MODE AUTO (default):
#   - Jika ANTHROPIC_API_KEY ada  → Claude Code CLI (`claude`)
#   - Jika tidak ada              → aichat + Ollama (model dari OLLAMA_SELECTED_MODEL
#                                   atau /tmp/ollama-env)
#
# Penggunaan:
#   ./run-claude.sh               # Auto-detect mode
#   ./run-claude.sh --cloud       # Paksa Claude Code CLI (butuh API key)
#   ./run-claude.sh --local       # Paksa aichat + Ollama
#   ./run-claude.sh --local llama3:latest  # Paksa Ollama + override model
# =============================================================================

set -euo pipefail

# ─── Konfigurasi ──────────────────────────────────────────────────────────────
OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"

# Baca env dari start-ollama.sh jika tersedia
if [[ -f /tmp/ollama-env ]]; then
  # shellcheck source=/dev/null
  source /tmp/ollama-env
fi

OLLAMA_SELECTED_MODEL="${OLLAMA_SELECTED_MODEL:-gemma4:latest}"

# ─── Warna ───────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${BLUE}ℹ️  $*${RESET}"; }
success() { echo -e "${GREEN}✅ $*${RESET}"; }
warn()    { echo -e "${YELLOW}⚠️  $*${RESET}"; }
error()   { echo -e "${RED}❌ $*${RESET}"; exit 1; }
header()  { echo -e "\n${BOLD}${CYAN}$*${RESET}\n"; }

# ─── Banner ───────────────────────────────────────────────────────────────────
echo -e "${BOLD}${CYAN}"
echo " ╔══════════════════════════════════════════════╗"
echo " ║   🤖 Claude / aichat Launcher               ║"
echo " ║   cloud : claude CLI  (ANTHROPIC_API_KEY)   ║"
echo " ║   local : aichat + Ollama  (no key needed)  ║"
echo " ╚══════════════════════════════════════════════╝"
echo -e "${RESET}"

# ─── Setup npm PATH ───────────────────────────────────────────────────────────
export NPM_CONFIG_PREFIX="${NPM_CONFIG_PREFIX:-$HOME/.npm-global}"
export PATH="$NPM_CONFIG_PREFIX/bin:$HOME/.local/bin:$PATH"

# ─── Parse argumen ────────────────────────────────────────────────────────────
MODE="auto"
EXTRA_ARGS=()

for arg in "$@"; do
  case "$arg" in
    --cloud|-c)  MODE="cloud" ;;
    --local|-l)  MODE="local" ;;
    --help|-h)
      echo "Penggunaan: $0 [--cloud|--local] [MODEL]"
      echo ""
      echo "  --cloud, -c     Paksa CLOUD MODE (claude CLI + Anthropic API)"
      echo "  --local, -l     Paksa LOCAL MODE (aichat + Ollama)"
      echo "  MODEL           Override nama model Ollama (hanya untuk --local)"
      echo ""
      echo "Contoh:"
      echo "  $0                         # Auto (cloud jika API key ada)"
      echo "  $0 --cloud                 # Claude Code CLI"
      echo "  $0 --local                 # aichat + Ollama (model dari start-ollama.sh)"
      echo "  $0 --local gemma4:latest   # aichat + Ollama dengan model spesifik"
      exit 0
      ;;
    *)
      EXTRA_ARGS+=("$arg")
      ;;
  esac
done

# Override model dari argumen jika ada
if [[ ${#EXTRA_ARGS[@]} -gt 0 ]]; then
  OLLAMA_SELECTED_MODEL="${EXTRA_ARGS[0]}"
  info "Model override dari argumen: ${OLLAMA_SELECTED_MODEL}"
fi

# ─── Auto-detect mode ─────────────────────────────────────────────────────────
if [[ "$MODE" == "auto" ]]; then
  if [[ -n "${ANTHROPIC_API_KEY:-}" ]]; then
    MODE="cloud"
    info "ANTHROPIC_API_KEY terdeteksi → CLOUD MODE (claude CLI)"
  else
    MODE="local"
    info "ANTHROPIC_API_KEY tidak diset → LOCAL MODE (aichat + Ollama)"
  fi
fi

# ─── CLOUD MODE: Claude Code CLI ──────────────────────────────────────────────
run_cloud() {
  header "☁️  CLOUD MODE: Claude Code CLI"

  if [[ -z "${ANTHROPIC_API_KEY:-}" ]]; then
    error "ANTHROPIC_API_KEY tidak diset!
   Set API key dulu:
   ${CYAN}export ANTHROPIC_API_KEY='sk-ant-...'${RESET}
   Atau gunakan LOCAL MODE: ${BOLD}$0 --local${RESET}"
  fi

  # Install Claude Code jika belum ada
  if ! command -v claude &>/dev/null; then
    warn "Claude Code CLI belum terinstall. Menginstall via npm..."
    npm install -g @anthropic-ai/claude-code --quiet \
      && success "Claude Code berhasil diinstall." \
      || error "Gagal install Claude Code. Coba: npm i -g @anthropic-ai/claude-code"
  fi

  success "Meluncurkan Claude Code CLI..."
  echo ""
  exec claude
}

# ─── LOCAL MODE: aichat + Ollama ──────────────────────────────────────────────
run_local() {
  header "🏠 LOCAL MODE: aichat + Ollama"

  # Cek aichat tersedia
  if ! command -v aichat &>/dev/null; then
    error "'aichat' tidak ditemukan.
   Pastikan Anda sudah menjalankan: ${BOLD}nix develop${RESET}"
  fi

  # Cek Ollama running
  if ! curl -s "${OLLAMA_HOST}/api/tags" &>/dev/null; then
    warn "Ollama belum berjalan. Jalankan dulu: ${BOLD}./start-ollama.sh${RESET}"
    read -rp "   Start Ollama sekarang? [Y/n]: " CONFIRM
    if [[ "${CONFIRM:-y}" =~ ^[Yy]$ ]]; then
      bash "$(dirname "$0")/start-ollama.sh"
      # Re-load env setelah start
      [[ -f /tmp/ollama-env ]] && source /tmp/ollama-env
    else
      error "Ollama tidak berjalan. Batalkan."
    fi
  fi

  local AICHAT_CFG_DIR="$HOME/.config/aichat"
  local AICHAT_CFG="$AICHAT_CFG_DIR/config.yaml"
  mkdir -p "$AICHAT_CFG_DIR"

  # Jika API key ada, tambahkan juga Claude sebagai opsi di aichat
  if [[ -n "${ANTHROPIC_API_KEY:-}" ]]; then
    info "ANTHROPIC_API_KEY juga tersedia → menambahkan Claude ke config aichat"
    cat > "$AICHAT_CFG" <<YAML
model: ollama:${OLLAMA_SELECTED_MODEL}
clients:
  - type: ollama
    api_base: ${OLLAMA_HOST}
  - type: claude
    api_key: ${ANTHROPIC_API_KEY}
YAML
  else
    # Hanya Ollama
    cat > "$AICHAT_CFG" <<YAML
model: ollama:${OLLAMA_SELECTED_MODEL}
clients:
  - type: ollama
    api_base: ${OLLAMA_HOST}
YAML
  fi

  success "Config aichat ditulis → model: ${BOLD}${OLLAMA_SELECTED_MODEL}${RESET}"
  success "Meluncurkan aichat..."
  echo ""
  exec aichat
}

# ─── Jalankan ─────────────────────────────────────────────────────────────────
case "$MODE" in
  cloud) run_cloud ;;
  local) run_local ;;
esac
