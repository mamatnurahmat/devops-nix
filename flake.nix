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
          ctop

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
          # Huawei Cloud CLI (hcloud) diinstall via shellHook
          gh
          git
          lazygit

          # Encryption & Secrets Management
          gnupg
          age
          sops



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
          echo "☁️  Huawei Cloud CLI loaded: hcloud"
          echo "🏢 Google Workspace CLI: GAM (gam7 via pip)"
          echo "🐍 Python Tools loaded: python3, pip, pipx"
          
          # Tambahkan ~/.local/bin ke PATH (misal untuk tool yang diinstall via pipx)
          export PATH="$HOME/.local/bin:$PATH"

          # Auto-install GAM (Google Workspace CLI) jika belum terinstall
          if ! command -v gam &>/dev/null; then
            echo "📦 Menginstall GAM (Google Workspace CLI) via pipx..."
            pipx install gam7 --quiet && echo "✅ GAM berhasil diinstall (gam). Jalankan 'gam version' untuk cek." || echo "⚠️  Gagal install GAM, coba manual: pipx install gam7"
          fi

          # Huawei Cloud CLI (KooCLI) dikonfigurasi via Docker Image (hcloudcli)

          # Info Huawei Cloud CLI
          echo "☁️  Huawei Cloud CLI tersedia. Gunakan 'hcloud configure' untuk setup awal."

          # Manajemen Docker/Colima daemon khusus untuk macOS
          if [ "$(uname)" = "Darwin" ]; then
            export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"
            if ! docker ps >/dev/null 2>&1; then
              echo "🐳 Docker daemon belum responsif. Memulai Colima..."
              if ! colima start --cpu 8 --memory 16; then
                echo "⚠️  Colima gagal start (kemungkinan crash disk lock). Melakukan recovery (force stop)..."
                colima stop -f || true
                colima start --cpu 8 --memory 16 || echo "🚨 Gagal menjalankan Colima. Silahkan cek error log dengan 'colima status'."
              fi
            fi
          else
            # Linux Fallback
            if [ -z "$DOCKER_HOST" ] && [ -S "/var/run/docker.sock" ] && [ ! -w "/var/run/docker.sock" ]; then
              echo "⚠️  Warning: /var/run/docker.sock is not writable. Consider adding your user to the 'docker' group."
            fi
          fi

          # Buat direktori konfigurasi KooCLI untuk menghindari root ownership via docker mount
          mkdir -p "$HOME/.hcloud"

          # Auto-install Huawei Cloud CLI Docker Image (hcloudcli)
          if docker ps >/dev/null 2>&1; then
            if ! docker image inspect hcloudcli &>/dev/null; then
              echo "📦 Membangun Docker Image untuk Huawei Cloud CLI (KooCLI)..."
              HW_TMP_DIR=$(mktemp -d)
              HW_ARCH="amd64"
              if [ "$(uname -m)" = "aarch64" ] || [ "$(uname -m)" = "arm64" ]; then HW_ARCH="arm64"; fi
              cat << DOCKERFILE > "$HW_TMP_DIR/Dockerfile"
FROM alpine:latest
RUN apk add --no-cache bash curl libc6-compat
RUN curl -sSL https://hwcloudcli.obs.cn-north-1.myhuaweicloud.com/cli/latest/huaweicloud-cli-linux-''${HW_ARCH}.tar.gz -o hcloud.tar.gz && \
    tar -zxvf hcloud.tar.gz && \
    mv hcloud /usr/local/bin/ && \
    rm hcloud.tar.gz
ENTRYPOINT ["/usr/local/bin/hcloud"]
DOCKERFILE
              docker build -t hcloudcli "$HW_TMP_DIR" >/dev/null 2>&1
              rm -rf "$HW_TMP_DIR"
              echo "✅ Huawei Cloud CLI Docker Image berhasil dibangun (hcloudcli)."
            fi
          else
            echo "⚠️  Docker belum berjalan, skip build Huawei Cloud CLI Docker Image."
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
            
            # Alias hcloud untuk menjalankan KooCLI di dalam Docker
            alias hcloud='docker run --rm -it -v ~/.hcloud:/root/.hcloud -v $(pwd):/workspace -w /workspace hcloudcli'
            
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
