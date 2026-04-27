#!/usr/bin/env bash

# =============================================================================
# start-ollama.sh
# Tugasnya:
#   1. Pastikan Ollama server sudah berjalan (start jika belum)
#   2. Tampilkan model yang tersedia
#   3. Pilih / pull model
#   4. Export OLLAMA_SELECTED_MODEL agar bisa dipakai script lain
#
# Penggunaan:
#   ./start-ollama.sh                  # Interaktif, pilih model
#   ./start-ollama.sh gemma4:latest    # Langsung set model
#   source ./start-ollama.sh           # Source agar env var ter-export ke shell
# =============================================================================

set -euo pipefail

# ─── Konfigurasi ──────────────────────────────────────────────────────────────
DEFAULT_MODEL="${DEFAULT_MODEL:-gemma4:latest}"
OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"
OLLAMA_LOG="/tmp/ollama-serve.log"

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
echo " ╔══════════════════════════════════════╗"
echo " ║   🦙 Ollama Server Manager           ║"
echo " ╚══════════════════════════════════════╝"
echo -e "${RESET}"

# ─── 1. Start Ollama Server jika belum jalan ──────────────────────────────────
header "🦙 Memastikan Ollama server aktif..."

if curl -s "${OLLAMA_HOST}/api/tags" &>/dev/null; then
  success "Ollama sudah berjalan di ${OLLAMA_HOST}"
else
  warn "Ollama belum berjalan. Menjalankan 'ollama serve' di background..."
  ollama serve >"${OLLAMA_LOG}" 2>&1 &
  OLLAMA_PID=$!
  echo "   PID: ${OLLAMA_PID} | Log: ${OLLAMA_LOG}"

  # Tunggu max 10 detik
  for i in {1..10}; do
    sleep 1
    if curl -s "${OLLAMA_HOST}/api/tags" &>/dev/null; then
      success "Ollama server berhasil start (PID: ${OLLAMA_PID})"
      break
    fi
    [[ $i -eq 10 ]] && { error "Ollama gagal start setelah 10 detik. Cek: ${OLLAMA_LOG}"; }
    echo -n "."
  done
  echo ""
fi

# ─── 2. Tampilkan & Pilih Model ───────────────────────────────────────────────
header "🤖 Daftar model Ollama yang terinstall:"

MODEL_LIST=$(ollama list 2>/dev/null | tail -n +2 | awk '{print $1}') || true

if [[ -z "$MODEL_LIST" ]]; then
  warn "Belum ada model yang terinstall."
  echo ""
  read -rp "   Nama model yang ingin di-pull (contoh: gemma4): " PULL_MODEL
  PULL_MODEL="${PULL_MODEL:-gemma4}"
  info "Menarik model '${PULL_MODEL}'..."
  ollama pull "${PULL_MODEL}" && success "Model '${PULL_MODEL}' berhasil di-pull." \
    || error "Gagal pull model '${PULL_MODEL}'."
  OLLAMA_SELECTED_MODEL="${PULL_MODEL}"
else
  # Tampilkan daftar terindeks
  echo "$MODEL_LIST" | nl -ba -nrz -w2
  echo ""

  # Gunakan argumen CLI jika ada
  if [[ -n "${1:-}" ]]; then
    OLLAMA_SELECTED_MODEL="$1"
    info "Model dari argumen: ${BOLD}${OLLAMA_SELECTED_MODEL}${RESET}"
  elif echo "$MODEL_LIST" | grep -q "^${DEFAULT_MODEL}$"; then
    OLLAMA_SELECTED_MODEL="$DEFAULT_MODEL"
    success "Auto-select model default: ${BOLD}${DEFAULT_MODEL}${RESET}"
  else
    warn "Model default '${DEFAULT_MODEL}' tidak ditemukan."
    FALLBACK=$(echo "$MODEL_LIST" | grep -i "gemma\|llama\|mistral" | head -1 || echo "$MODEL_LIST" | head -1)
    read -rp "   Pilih model (Enter untuk '${FALLBACK}'): " USER_MODEL
    OLLAMA_SELECTED_MODEL="${USER_MODEL:-$FALLBACK}"
    info "Menggunakan model: ${BOLD}${OLLAMA_SELECTED_MODEL}${RESET}"
  fi
fi

# ─── 3. Export & Simpan ke file sementara ─────────────────────────────────────
export OLLAMA_SELECTED_MODEL
export OLLAMA_HOST

# Tulis ke file agar bisa dibaca script lain tanpa perlu source
echo "OLLAMA_SELECTED_MODEL=${OLLAMA_SELECTED_MODEL}" > /tmp/ollama-env
echo "OLLAMA_HOST=${OLLAMA_HOST}" >> /tmp/ollama-env

echo ""
success "Ollama siap → Model: ${BOLD}${OLLAMA_SELECTED_MODEL}${RESET}"
echo -e "   ${CYAN}Jalankan sekarang:${RESET}"
echo -e "   ${BOLD}./run-claude.sh${RESET}          # Launch Claude/aichat"
echo -e "   ${BOLD}ollama run ${OLLAMA_SELECTED_MODEL}${RESET}    # Chat langsung via Ollama"
echo ""
