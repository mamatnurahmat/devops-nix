{
  description = "DevOps Tools Environment (CNCF Stack + ZSH)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { 
        inherit system; 
        config.allowUnfree = true; 
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = with pkgs; [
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
          google-cloud-sdk
          gh

          # Encryption & Secrets Management
          gnupg
          age
          sops

          # AI & LLM Tools
          aichat        # Universal LLM CLI untuk Claude, Gemini, OpenAI, Groq, dll
          nodejs        # Runtime agar bisa install official npm Claude Code / Gemini CLI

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
        ];

        shellHook = ''
          echo "🚀 Welcome to the DevOps Nix Environment!"
          echo "☁️  CNCF Tools loaded: kubectl, helm, kustomize, argocd, flux, k9s, dsb."
          echo "🐍 Python Tools loaded: python3, pip, pipx"
          echo "🤖 AI Tools loaded: aichat (Universal), nodejs (Untuk claude/gemini natives)"
          
          # Setup folder global npm agar install package LLM dari npm tidak bentrok permission read-only Nix
          export NPM_CONFIG_PREFIX="$HOME/.npm-global"
          export PATH="$NPM_CONFIG_PREFIX/bin:$PATH"

          # Only drop into zsh if we are not already in it inside the nix shell
          if [ -z "$IN_NIX_DEV_ENV" ]; then
            export IN_NIX_DEV_ENV=1
            
            # Create a custom config dir
            export ZDOTDIR=$(mktemp -d)
           a 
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
    };
}
