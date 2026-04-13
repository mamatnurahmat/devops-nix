# Product Requirements Document (PRD)

## Project: DevOps Nix Environment

---

### 1. Project Overview
**Name**: DevOps Nix Environment  
**Description**: A deterministic, reproducible, and sandboxed developer environment powered by Nix Flakes, designed specifically for Cloud Native (CNCF) operations, infrastructure management, and GitOps workflows. 

### 2. Goals & Objectives
- **Reproducibility**: Eliminate the "it works on my machine" problem by explicitly defining all required tools and versions.
- **Portability**: Allow any developer jumping into the DevOps workflows to instantly get a fully featured toolchain without manual installation.
- **Seamless Local Integration**: Provide a great developer experience by injecting necessary tools without permanently overriding the user's native ZSH or `.zshrc` workflow or breaking original `$PATH` environment variables.

### 3. Core Features
1. **Bootstrap Script (`init.sh`)**: 
   - Automates the installation of Nix if it is not installed.
   - Automatically enables Nix `experimental-features` (Nix Command and Flakes).
   - Utilizes `exec` for a clean shell replacement.
2. **CNCF Toolchain**:
   - Out-of-the-box Kubernetes cluster operations tools (`kubectl`, `helm`, `kustomize`, `k9s`, `stern`, `kubectx`).
   - Declarative infrastructure tools (`terraform` - correctly overridden for unfree BSL license constraint).
   - GitOps CLI binaries (`argocd`, `fluxcd`).
3. **Scripting and Automation**:
   - Essential parsing tools (`jq`, `yq`).
   - Python scripting and package isolation utilities (`python3`, `pip`, `pipx`).
4. **Shell & Developer Experience**:
   - Starts an isolated yet deeply integrated `zsh` session.
   - Loads standard `~/.zshrc` while safely injecting auto-suggestions and syntax highlighting directly from the Nix store.
   - Enforces a clean interactive terminal using the fast cross-shell prompt `starship`.

### 4. Technical Specifications
- **Architecture**: Nix Flakes (`flake.nix`).
- **Dependencies Evaluator**: `NixOS/nixpkgs/nixos-unstable` explicitly set with `allowUnfree = true`.
- **Environment Entry Point**: `nix develop` shellHook.

### 5. Intended Audience (LLM Context)
When an LLM (Language Model Agent) accesses this repository to perform DevOps automations or scripting, it **MUST** recognize the following project boundaries:
1. All tooling is strictly managed by `flake.nix`.
2. If new tooling is needed (e.g., `ansible`, `awscli`), it should be explicitly appended to the `buildInputs` array in `flake.nix` rather than installed via traditional package managers (`apt`, `brew`).
3. Environment initialization happens seamlessly via `./init.sh` or through `direnv` hooking into `.envrc`. Any background bash automation should inherit the environment before running operational commands.
