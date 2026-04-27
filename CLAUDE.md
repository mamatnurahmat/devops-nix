# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **Nix Flake** project that provides a reproducible, sandboxed DevOps environment with Cloud Native (CNCF) tools. It creates an isolated development shell with Kubernetes tooling, IaC tools, AI/LLM CLIs, and a customized ZSH experience.

## Environment Entry

Enter the development environment using one of these methods:

```bash
# Option 1: Bootstrap script (installs Nix if missing, enables Flakes)
./init.sh

# Option 2: Direct nix develop (requires Nix with Flakes enabled)
nix develop

# Option 3: Automatic via direnv (environment loads when entering directory)
direnv allow
```

The shellHook in `flake.nix` automatically:
- Installs Claude Code via npm if not present (`npm install -g @anthropic-ai/claude-code`)
- Configures npm global prefix at `$HOME/.npm-global` to avoid Nix store permission issues
- Starts Colima (macOS Docker daemon) if not running
- Launches an isolated ZSH session with user's `~/.zshrc` sourced plus Nix-provided plugins

## Architecture

### Single Source of Truth

**`flake.nix`** is the only file that defines all tools. The `buildInputs` array contains all packages (kubectl, terraform, python3, etc.). There are no separate requirements.txt, package.json, or other dependency files.

### Key Architecture Patterns

1. **Multi-system support**: Uses `forAllSystems` with `x86_64-linux`, `aarch64-linux`, `x86_64-darwin`, `aarch64-darwin`
2. **Platform-conditional packages**: 
   - `k3s` only on Linux (`pkgs.lib.optional pkgs.stdenv.isLinux`)
   - `colima` only on Darwin (`pkgs.lib.optional pkgs.stdenv.isDarwin`)
3. **ZSH isolation strategy**: Creates a temporary `ZDOTDIR`, sources user's `~/.zshrc`, then restores Nix PATH to prevent user's PATH from overriding Nix binaries
4. **Docker on macOS**: Uses Colima with socket at `$HOME/.colima/default/docker.sock`

## Adding New Tools

To add a tool, append it to the `buildInputs` array in `flake.nix`:

```nix
buildInputs = with pkgs; [
  # ... existing tools ...
  awscli2        # Example: AWS CLI
  azure-cli      # Example: Azure CLI
];
```

Then exit and re-enter the shell (`exit` then `nix develop` or `direnv reload`).

## Tool Categories (reference from TOOLS.md)

- **Kubernetes**: kubectl, helm, kustomize, k9s, kubectx, stern
- **GitOps**: argocd, fluxcd
- **IaC**: terraform, ansible, ansible-lint
- **Cloud**: google-cloud-sdk (gcloud), gh
- **Security**: gnupg (gpg), age, sops
- **AI/LLM**: aichat, nodejs (for npm claude-code/gemini-cli), ollama
- **Scripting**: python3, pip, pipx, jq, yq, direnv
- **Terminal**: zsh, zsh-autosuggestions, zsh-syntax-highlighting, starship

## Important Paths

- `NPM_CONFIG_PREFIX`: `$HOME/.npm-global` — npm global packages installed here
- `ZDOTDIR`: Temporary directory created by shellHook for isolated ZSH config
- Docker socket (macOS): `unix://$HOME/.colima/default/docker.sock`
