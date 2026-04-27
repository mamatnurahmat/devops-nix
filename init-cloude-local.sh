#!/usr/bin/env bash

# =============================================================================
# init-cloude-local.sh  (Orchestrator)
# Menjalankan start-ollama.sh lalu run-claude.sh secara berurutan.
# Gunakan ini jika ingin satu command untuk start Ollama + launch Claude/aichat.
#
# Penggunaan:
#   ./init-cloude-local.sh               # Auto (cloud jika API key ada)
#   ./init-cloude-local.sh --local       # Paksa local (Ollama + aichat)
#   ./init-cloude-local.sh --cloud       # Paksa cloud (Claude Code CLI)
#   ./init-cloude-local.sh --local gemma4:latest
#
# Atau jalankan terpisah:
#   ./start-ollama.sh                    # 1. Start & pilih model Ollama
#   ./run-claude.sh --local              # 2. Launch aichat dengan model terpilih
# =============================================================================

set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Warna
BOLD='\033[1m'; CYAN='\033[0;36m'; RESET='\033[0m'

echo -e "${BOLD}${CYAN}"
echo " ╔══════════════════════════════════════════════╗"
echo " ║   🚀 DevOps Nix — Claude Launcher           ║"
echo " ║   Orchestrator: Ollama → Claude/aichat      ║"
echo " ╚══════════════════════════════════════════════╝"
echo -e "${RESET}"

# ─── Parse argumen ────────────────────────────────────────────────────────────
MODE=""
MODEL_ARG=""

for arg in "$@"; do
  case "$arg" in
    --local|-l) MODE="--local" ;;
    --cloud|-c) MODE="--cloud" ;;
    --help|-h)
      echo "Penggunaan: $0 [--cloud|--local] [MODEL]"
      echo ""
      echo "  --cloud, -c     Claude Code CLI (butuh ANTHROPIC_API_KEY)"
      echo "  --local, -l     aichat + Ollama lokal (tanpa API key)"
      echo ""
      echo "Atau jalankan script secara terpisah:"
      echo "  ./start-ollama.sh [MODEL]   # Start server + pilih model"
      echo "  ./run-claude.sh [--cloud|--local] [MODEL]"
      exit 0
      ;;
    --*) ;;  # skip flag lain
    *)   MODEL_ARG="$arg" ;;
  esac
done

# ─── Jika local mode, start Ollama dulu ───────────────────────────────────────
# Cloud mode tidak butuh Ollama
if [[ "$MODE" == "--local" ]] || [[ -z "${ANTHROPIC_API_KEY:-}" && "$MODE" != "--cloud" ]]; then
  echo -e "${CYAN}[1/2] Menjalankan start-ollama.sh...${RESET}"
  bash "${DIR}/start-ollama.sh" "${MODEL_ARG:-}"
  echo ""
fi

# ─── Launch Claude / aichat ───────────────────────────────────────────────────
echo -e "${CYAN}[2/2] Menjalankan run-claude.sh...${RESET}"
exec bash "${DIR}/run-claude.sh" ${MODE:-} ${MODEL_ARG:+"$MODEL_ARG"}
