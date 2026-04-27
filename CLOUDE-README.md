# 🤖 Claude Code: Panduan Penggunaan di Nix DevOps

README ini berisi panduan lengkap untuk menggunakan **Claude Code CLI** dan **LLM lokal (Ollama)** di dalam lingkungan Nix DevOps ini.

---

## ⚠️ Perbedaan Penting: Cloud vs Local Mode

| Fitur | ☁️ Cloud Mode (Claude Code) | 🏠 Local Mode (aichat+Ollama) |
|---|---|---|
| **Backend** | Anthropic API | Ollama (lokal) |
| **API Key** | Wajib (`ANTHROPIC_API_KEY`) | Tidak perlu |
| **Model** | Claude 3.5/3.7 (Sonnet, Haiku) | gemma3, llama3, mistral, dll |
| **Tools bawaan** | ✅ Web search, bash, editor | ❌ Tidak ada tool bawaan |
| **Biaya** | Ada (credits API) | Gratis |
| **Command** | `claude` | `aichat` / `./init-cloude-local.sh --local` |

> **Catatan**: Claude Code CLI (`@anthropic-ai/claude-code`) adalah tool resmi Anthropic.  
> `ollama launch claude` **TIDAK VALID** dan menjadi penyebab error tool-not-found.  
> Ollama hanya menjalankan model open-source lokal, **bukan** Claude Code.

---

## ☁️ CLOUD MODE: Claude Code + Anthropic API

### Prasyarat
1. **Anthropic API Key** dari [console.anthropic.com](https://console.anthropic.com/)
2. Saldo Credits tersedia di akun Anda

### Setup & Menjalankan

```bash
# 1. Set API key (tambahkan ke ~/.zshrc agar permanen)
export ANTHROPIC_API_KEY='sk-ant-api03-...'

# 2. Masuk ke Nix dev environment
cd ~/devops-nix
nix develop   # atau otomatis via direnv

# 3. Jalankan Claude Code
claude

# Mode non-interaktif (satu pertanyaan)
claude "bagaimana cara deploy helm chart ini?"

# Dengan konteks file
claude --file ./deployment.yaml "review konfigurasi ini"
```

### Perintah Berguna di Mode Interaktif

| Perintah | Fungsi |
|---|---|
| `/help` | Tampilkan bantuan |
| `/compact` | Kompres riwayat (hemat token) |
| `/clear` | Hapus riwayat percakapan |
| `/exit` | Keluar |

---

## 🏠 LOCAL MODE: aichat + Ollama (Tanpa API Key)

### Cara 1: Script Otomatis

```bash
# Jalankan dengan auto-detect mode
./init-cloude-local.sh

# Paksa local mode (Ollama)
./init-cloude-local.sh --local

# Dengan model spesifik
./init-cloude-local.sh --local gemma3
```

### Cara 2: aichat Langsung

```bash
# 1. Pastikan Ollama berjalan
ollama serve &

# 2. Pull model (jika belum ada)
ollama pull gemma3

# 3. Jalankan aichat dengan Ollama
aichat --model ollama:gemma3:latest

# Satu pertanyaan non-interaktif
aichat --model ollama:gemma3:latest "jelaskan apa itu kubernetes"
```

### Konfigurasi aichat untuk Ollama

```yaml
# ~/.config/aichat/config.yaml
model: ollama:gemma3:latest
clients:
  - type: ollama
    api_base: http://localhost:11434
```

---

## 🔧 Troubleshooting

### Error: "I do not have a specific tool defined for general web searching"
**Penyebab**: Menjalankan `ollama launch claude` — ini **tidak valid**.  
**Solusi**: Gunakan `claude` (cloud mode) atau `aichat` (local mode) sesuai tabel di atas.

### Error: Claude tidak ditemukan
```bash
# Install ulang manual
export NPM_CONFIG_PREFIX="$HOME/.npm-global"
export PATH="$NPM_CONFIG_PREFIX/bin:$PATH"
npm install -g @anthropic-ai/claude-code
```

### Error: Ollama server tidak berjalan
```bash
# Start ollama
ollama serve
# Cek status
curl http://localhost:11434/api/tags
```

### Error: ANTHROPIC_API_KEY tidak diset
```bash
# Cek apakah key sudah diset
echo $ANTHROPIC_API_KEY

# Set key
export ANTHROPIC_API_KEY='sk-ant-...'

# Tambahkan ke ~/.zshrc agar permanen
echo "export ANTHROPIC_API_KEY='sk-ant-...'" >> ~/.zshrc
```

---

## 📦 Tools AI yang Tersedia di Environment Ini

| Tool | Command | Fungsi |
|---|---|---|
| **Claude Code** | `claude` | Coding assistant AI (Anthropic API) |
| **aichat** | `aichat` | Universal LLM CLI (Claude, Gemini, OpenAI, Ollama) |
| **Ollama** | `ollama` | Local LLM runner (gemma3, llama3, mistral) |

---

*Dibuat untuk Mamatnurahmat - DevOps Nix Environment*
