{
  description = "DevOps Tools Environment (CNCF Stack + ZSH)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { 
            inherit system; 
            config.allowUnfree = true; 
          };
        in
        {
          default = pkgs.mkShell {
        buildInputs = with pkgs; [
          # Container & Local Kubernetes
          docker
          docker-compose
          docker-buildx
          kind
          arkade

          # CNCF Stack & Cloud Native Tools
          kubectl
          kubernetes-helm
          kustomize
          argocd
          fluxcd
          k9s
          yq
          jq
          kubectx
          stern
          terraform
          ansible
          ansible-lint

          # Cloud Service & Version Control
          google-cloud-sdk    # GCP CLI (gcloud, gsutil, bq)
          gh
          git

          # Encryption & Secrets Management
          gnupg
          age
          sops

          # AI & LLM Tools
          aichat        # Universal LLM CLI untuk Claude, Gemini, OpenAI, Groq, dll
          nodejs        # Runtime agar bisa install official npm Claude Code / Gemini CLI
          ollama        # Local LLM runner (llama3, mistral, gemma, dsb.)
          uv            # Fast Python package/env manager (untuk litellm proxy lokal)

          # Python & Pip
          python3
          python3Packages.pip
          pipx

          # Terminal & ZSH Plugins
          zsh
          zsh-autosuggestions
          zsh-syntax-highlighting
          starship
          direnv
        ] ++ pkgs.lib.optional pkgs.stdenv.isLinux k3s
          ++ pkgs.lib.optional pkgs.stdenv.isDarwin colima;

        shellHook = ''
          echo "🚀 Welcome to the DevOps Nix Environment!"
          echo "☁️  CNCF Tools loaded: kubectl, helm, kustomize, argocd, flux, k9s, dsb."
          echo "☁️  GCP CLI loaded: gcloud, gsutil, bq"
          echo "🏢 Google Workspace CLI: GAM (gam7 via pip)"
          echo "🐍 Python Tools loaded: python3, pip, pipx, uv"
          echo "🤖 AI Tools loaded: aichat, ollama (local LLM), claude-code (npm), nodejs"
          
          # Setup folder global npm agar install package LLM dari npm tidak bentrok permission read-only Nix
          export NPM_CONFIG_PREFIX="$HOME/.npm-global"
          export PATH="$NPM_CONFIG_PREFIX/bin:$HOME/.local/bin:$HOME/.local/share/uv/tools/bin:$PATH"

          # Auto-install Claude Code jika belum terinstall
          if ! command -v claude &>/dev/null; then
            echo "📦 Menginstall Claude Code CLI..."
            npm install -g @anthropic-ai/claude-code --quiet && echo "✅ Claude Code berhasil diinstall (claude)" || echo "⚠️  Gagal install Claude Code, coba manual: npm i -g @anthropic-ai/claude-code"
          fi

          # Auto-install GAM (Google Workspace CLI) jika belum terinstall
          if ! command -v gam &>/dev/null; then
            echo "📦 Menginstall GAM (Google Workspace CLI)..."
            pip install --user gam7 --quiet && echo "✅ GAM berhasil diinstall (gam). Jalankan 'gam version' untuk cek." || echo "⚠️  Gagal install GAM, coba manual: pip install --user gam7"
          fi

          # Info GCP CLI
          echo "☁️  GCP CLI tersedia. Gunakan 'gcloud init' untuk setup awal."

          # Info Ollama
          echo "🦙 Ollama tersedia. Gunakan 'ollama serve' untuk menjalankan server lokal."

          # ── Info Claude Code ────────────────────────────────────────────────
          echo ""
          echo "╔══════════════════════════════════════════════════════════════╗"
          echo "║  🤖 Claude Code Usage                                       ║"
          echo "║  CLOUD (Anthropic API):                                     ║"
          echo "║    export ANTHROPIC_API_KEY='sk-ant-...'                    ║"
          echo "║    claude                                                   ║"
          echo "║  LOCAL (Ollama - no API key needed):                        ║"
          echo "║    ./init-cloude-local.sh --local                           ║"
          echo "║    aichat --model ollama:gemma3:latest                      ║"
          echo "╚══════════════════════════════════════════════════════════════╝"

          # Manajemen Docker/Colima daemon khusus untuk macOS
          if [ "$(uname)" = "Darwin" ]; then
            export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"
            if ! docker ps >/dev/null 2>&1; then
              echo "🐳 Docker daemon belum responsif. Memulai Colima..."
              if ! colima start; then
                echo "⚠️  Colima gagal start (kemungkinan crash disk lock). Melakukan recovery (force stop)..."
                colima stop -f || true
                colima start || echo "🚨 Gagal menjalankan Colima. Silahkan cek error log dengan 'colima status'."
              fi
            fi
          else
            # Linux Fallback
            if [ -z "$DOCKER_HOST" ] && [ -S "/var/run/docker.sock" ] && [ ! -w "/var/run/docker.sock" ]; then
              echo "⚠️  Warning: /var/run/docker.sock is not writable. Consider adding your user to the 'docker' group."
            fi
          fi

          # Only drop into zsh if we are not already in it inside the nix shell
          if [ -z "$IN_NIX_DEV_ENV" ]; then
            export IN_NIX_DEV_ENV=1
            
            # Create a custom config dir
            export ZDOTDIR=$(mktemp -d)
            
            cat << 'EOF' > "$ZDOTDIR/.zshrc"
            # Simpan PATH bawaan Nix agar tidak tertimpa ~/.zshrc asli
            export NIX_ENV_PATH="$PATH"
            
            # Source konfigurasi zsh asli sistem/user (default zsh mode pengguna)
            if [ -f "$HOME/.zshrc" ]; then
              source "$HOME/.zshrc"
            fi
            
            # Kembalikan / gabungkan PATH Nix setelah meload zshrc pengguna
            # Ini mencegah issue command (seperti flux/python) tidak ditemukan
            export PATH="$NIX_ENV_PATH:$PATH"
            
            # Tambahkan path Antigravity IDE agar command 'antigravity' bisa diakses
            if [ -n "$ANTIGRAVITY_EDITOR_APP_ROOT" ] && [ -d "$ANTIGRAVITY_EDITOR_APP_ROOT/bin" ]; then
              export PATH="$PATH:$ANTIGRAVITY_EDITOR_APP_ROOT/bin"
            elif [ -d "/Applications/Antigravity.app/Contents/Resources/app/bin" ]; then
              export PATH="$PATH:/Applications/Antigravity.app/Contents/Resources/app/bin"
            fi
            
            # Alias agy untuk Antigravity IDE
            alias agy="antigravity"
            
            # Aktifkan plugin ZSH dari Nix
            source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
            source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
            
            # Aktifkan prompt Starship
            eval "$(starship init zsh)"
EOF
            
            # Eksekusi zsh supaya me-replace bash nix default
            exec ${pkgs.zsh}/bin/zsh
          fi
        '';
          };
        }
      );
    };
}
