#!/usr/bin/env bash

# =============================================================================
# init-cloude-local.sh
# Jalankan Claude Code dengan dua mode:
#   1. LOCAL MODE  : Pakai Ollama sebagai backend LLM (via OpenAI-compat proxy)
#   2. CLOUD MODE  : Pakai Anthropic API langsung (butuh ANTHROPIC_API_KEY)
#
# CATATAN:
#   Claude Code CLI (@anthropic-ai/claude-code) adalah tool resmi Anthropic,
#   BUKAN model yang bisa dijalankan via 'ollama run'. Claude Code membutuhkan
#   backend API yang kompatibel dengan Anthropic Messages API.
#
#   Untuk LOCAL MODE, kita menggunakan 'litellm' sebagai proxy yang menerjemahkan
#   Anthropic API → Ollama/OpenAI API, atau langsung gunakan 'aichat' yang sudah
#   mendukung Ollama sebagai backend.
# =============================================================================

set -euo pipefail

# ─── Konfigurasi Default ──────────────────────────────────────────────────────
DEFAULT_MODEL="gemma3:latest"
OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"
PROXY_PORT=4000

# Warna terminal
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ─── Helper ───────────────────────────────────────────────────────────────────
info()    { echo -e "${BLUE}ℹ️  $*${RESET}"; }
success() { echo -e "${GREEN}✅ $*${RESET}"; }
warn()    { echo -e "${YELLOW}⚠️  $*${RESET}"; }
error()   { echo -e "${RED}❌ $*${RESET}"; }
header()  { echo -e "\n${BOLD}${CYAN}$*${RESET}\n"; }

# ─── Banner ───────────────────────────────────────────────────────────────────
show_banner() {
  echo -e "${BOLD}${CYAN}"
  echo " ╔══════════════════════════════════════════════╗"
  echo " ║    Claude Code - Nix DevOps Launcher 🚀     ║"
  echo " ║  cloud mode: Anthropic API (ANTHROPIC_KEY)  ║"
  echo " ║  local mode: Ollama + aichat (no key)       ║"
  echo " ╚══════════════════════════════════════════════╝"
  echo -e "${RESET}"
}

# ─── Setup PATH npm-global ────────────────────────────────────────────────────
setup_path() {
  export NPM_CONFIG_PREFIX="${NPM_CONFIG_PREFIX:-$HOME/.npm-global}"
  export PATH="$NPM_CONFIG_PREFIX/bin:$HOME/.local/bin:$PATH"
}

# ─── Cek Claude Code CLI ─────────────────────────────────────────────────────
ensure_claude_installed() {
  if ! command -v claude &>/dev/null; then
    warn "Claude Code CLI tidak ditemukan. Mencoba install via npm..."
    npm install -g @anthropic-ai/claude-code --quiet \
      && success "Claude Code berhasil diinstall." \
      || { error "Gagal install Claude Code. Coba manual: npm i -g @anthropic-ai/claude-code"; exit 1; }
  fi
  success "Claude Code CLI: $(claude --version 2>/dev/null || echo 'OK')"
}

# ─── Cek Ollama Running ───────────────────────────────────────────────────────
ensure_ollama_running() {
  header "🦙 Memastikan Ollama server aktif..."

  if ! curl -s "${OLLAMA_HOST}/api/tags" &>/dev/null; then
    warn "Ollama server belum berjalan. Menjalankan 'ollama serve' di background..."
    ollama serve >/tmp/ollama-serve.log 2>&1 &
    local OLLAMA_PID=$!
    echo "   PID: $OLLAMA_PID | Log: /tmp/ollama-serve.log"
    sleep 4

    if ! curl -s "${OLLAMA_HOST}/api/tags" &>/dev/null; then
      error "Ollama server gagal start. Cek log: /tmp/ollama-serve.log"
      exit 1
    fi
    success "Ollama server berhasil start (PID: $OLLAMA_PID)"
  else
    success "Ollama server sudah berjalan di ${OLLAMA_HOST}"
  fi
}

# ─── Pilih Model Ollama ───────────────────────────────────────────────────────
pick_ollama_model() {
  header "🤖 Model Ollama yang tersedia:"

  local model_list
  model_list=$(ollama list 2>/dev/null | tail -n +2 | awk '{print $1}') || true

  if [[ -z "$model_list" ]]; then
    warn "Tidak ada model Ollama yang terinstall."
    local pull_model
    read -rp "   Masukkan nama model yang ingin di-pull (contoh: gemma3): " pull_model
    pull_model="${pull_model:-gemma3}"
    info "Menarik model '$pull_model'..."
    ollama pull "$pull_model" && success "Model '$pull_model' berhasil di-pull." \
      || { error "Gagal pull model."; exit 1; }
    SELECTED_MODEL="$pull_model"
    return
  fi

  echo "$model_list" | nl -ba -nrz -w2
  echo ""

  if echo "$model_list" | grep -q "^${DEFAULT_MODEL}$"; then
    SELECTED_MODEL="$DEFAULT_MODEL"
    success "Auto-selected model default: ${BOLD}${DEFAULT_MODEL}${RESET}"
  else
    warn "Model default '${DEFAULT_MODEL}' tidak ditemukan."
    local fallback
    fallback=$(echo "$model_list" | grep -i "gemma\|llama\|mistral" | head -1 || true)
    [[ -z "$fallback" ]] && fallback=$(echo "$model_list" | head -1)

    read -rp "   Pilih model (Enter untuk '${fallback}'): " user_model
    SELECTED_MODEL="${user_model:-$fallback}"
    info "Menggunakan model: ${BOLD}${SELECTED_MODEL}${RESET}"
  fi
}

# ─── MODE LOCAL: Gunakan aichat (Ollama backend) ──────────────────────────────
launch_local_mode() {
  header "🏠 LOCAL MODE: aichat + Ollama (${SELECTED_MODEL})"

  if ! command -v aichat &>/dev/null; then
    error "'aichat' tidak ditemukan. Pastikan Anda sudah menjalankan 'nix develop'."
    exit 1
  fi

  # Auto-setup config aichat agar Ollama dikenali sebagai provider
  local aichat_config_dir="$HOME/.config/aichat"
  local aichat_config="$aichat_config_dir/config.yaml"
  mkdir -p "$aichat_config_dir"

  if [[ ! -f "$aichat_config" ]]; then
    info "Membuat konfigurasi aichat baru di $aichat_config..."
    cat > "$aichat_config" <<YAML
model: ollama:${SELECTED_MODEL}
clients:
  - type: ollama
    api_base: ${OLLAMA_HOST}
YAML
    success "Konfigurasi aichat dibuat."
  else
    # Pastikan Ollama client sudah ada di config
    if ! grep -q "type: ollama" "$aichat_config"; then
      info "Menambahkan Ollama client ke konfigurasi aichat yang sudah ada..."
      cat >> "$aichat_config" <<YAML

  - type: ollama
    api_base: ${OLLAMA_HOST}
YAML
      success "Ollama client ditambahkan ke config aichat."
    else
      info "Konfigurasi aichat sudah ada: $aichat_config"
    fi
    # Update model yang aktif ke model yang dipilih
    sed -i.bak "s|^model:.*|model: ollama:${SELECTED_MODEL}|" "$aichat_config" 2>/dev/null || true
    info "Model aktif di-update ke: ollama:${SELECTED_MODEL}"
  fi

  success "Meluncurkan aichat dengan model: ${BOLD}${SELECTED_MODEL}${RESET}"
  exec aichat
}

# ─── MODE CLOUD: Jalankan Claude Code dengan Anthropic API ───────────────────
launch_cloud_mode() {
  header "☁️  CLOUD MODE: Claude Code + Anthropic API"

  if [[ -z "${ANTHROPIC_API_KEY:-}" ]]; then
    error "ANTHROPIC_API_KEY tidak diset!"
    echo ""
    echo "   Set API key terlebih dahulu:"
    echo -e "   ${CYAN}export ANTHROPIC_API_KEY='sk-ant-...'${RESET}"
    echo ""
    echo "   Dapatkan API key di: https://console.anthropic.com/"
    echo ""
    echo "   ─── ATAU ─── Gunakan LOCAL MODE (tanpa API key):"
    echo -e "   ${CYAN}$0 --local${RESET}"
    exit 1
  fi

  ensure_claude_installed

  success "API Key terdeteksi. Meluncurkan Claude Code..."
  echo ""
  exec claude "$@"
}

# ─── Main ─────────────────────────────────────────────────────────────────────
main() {
  show_banner
  setup_path

  # Parse argumen
  local mode="auto"
  local extra_args=()

  for arg in "$@"; do
    case "$arg" in
      --local|-l)   mode="local" ;;
      --cloud|-c)   mode="cloud" ;;
      --help|-h)
        echo "Penggunaan: $0 [OPSI] [MODEL]"
        echo ""
        echo "Opsi:"
        echo "  --local, -l     Paksa LOCAL MODE (aichat + Ollama)"
        echo "  --cloud, -c     Paksa CLOUD MODE (Claude Code + Anthropic API)"
        echo "  --help, -h      Tampilkan bantuan ini"
        echo ""
        echo "Contoh:"
        echo "  $0                  # Auto-detect mode berdasarkan ANTHROPIC_API_KEY"
        echo "  $0 --local          # Selalu pakai Ollama lokal"
        echo "  $0 --cloud          # Selalu pakai Anthropic API"
        echo "  $0 --local gemma3   # Pakai Ollama dengan model gemma3"
        exit 0
        ;;
      *)
        extra_args+=("$arg")
        ;;
    esac
  done

  # Override model dari argumen jika ada
  if [[ ${#extra_args[@]} -gt 0 ]]; then
    SELECTED_MODEL="${extra_args[0]}"
    info "Model override dari argumen: $SELECTED_MODEL"
  fi

  # Auto-detect mode
  if [[ "$mode" == "auto" ]]; then
    if [[ -n "${ANTHROPIC_API_KEY:-}" ]]; then
      mode="cloud"
      info "ANTHROPIC_API_KEY terdeteksi → menggunakan CLOUD MODE"
    else
      mode="local"
      info "ANTHROPIC_API_KEY tidak diset → menggunakan LOCAL MODE (Ollama)"
    fi
  fi

  # Jalankan sesuai mode
  if [[ "$mode" == "local" ]]; then
    ensure_ollama_running
    if [[ -z "${SELECTED_MODEL:-}" ]]; then
      pick_ollama_model
    fi
    launch_local_mode
  else
    launch_cloud_mode "${extra_args[@]:-}"
  fi
}

# Jalankan
main "$@"
