# DevOps Nix Environment

Ini adalah Nix Flake yang mensetup environment untuk bekerja dengan tools DevOps dan Cloud Native (CNCF) secara modern dan terisolasi.

## 🛠️ Stack Tools Terinstall

- **Kubernetes**: `kubectl`, `helm`, `kustomize`, `k9s`, `kubectx`, `stern`
- **GitOps**: `argocd`, `fluxcd`
- **IaC & Automation**: `terraform`, `ansible`, `ansible-lint`
- **Cloud & VCS**: `gcloud` (Google Cloud CLI), `gh` (GitHub CLI)
- **Security & Secrets**: `gpg`, `age`, `sops`
- **AI & LLMs**: `aichat` (Universal LLM CLI), `nodejs` (Untuk integrasi npm `claude-code` & `gemini-cli`)
- **Python Stack**: `python3`, `pip`, `pipx`
- **Utilities**: `jq`, `yq`, `direnv`
- **Terminal Shell**: `zsh` terintegrasi dengan konfigurasi *default local* (`~/.zshrc`) milik Anda, ditambah `zsh-autosuggestions`, `zsh-syntax-highlighting`, dan `starship` prompt berjalan on-the-fly.

## 🚀 Cara Penggunaan

Cukup jalankan script launcher:

```bash
./init.sh
```

Atau jika Anda tidak menggunakan init script, Anda bisa langsung menjalankan perintah Nix:
```bash
nix develop
```

Proses ini secara otomatis akan menginisialisasi sesi environment `zsh` yang sudah diperkaya toolset dan memastikan `$PATH` environment original Anda terlindungi sehingga tools berjalan normal tanpa bentrok.

### Otomatisasi dengan Direnv

Jika Anda ingin environment ini aktif secara otomatis setiap masuk ke dalam folder, gunakan `direnv`:

1. Pastikan Anda sudah menginstall `direnv`.
2. Jalankan perintah `direnv allow` di dalam folder ini.
3. Environment Nix dan toolset otomatis ter-load ketika Anda berpindah direktori ke workspace ini.
