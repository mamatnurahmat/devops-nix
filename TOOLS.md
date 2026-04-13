# 🛠️ DevOps Environment Stack

Dokumen ini berisi rincian seluruh tool dan dependency yang terakumulasi dan secara otomatis ter-load ke dalam Nix DevOps Environment Anda. Segala penambahan tool baru harus secara eksklusif dikelola lewat array `buildInputs` pada file utama `flake.nix`.

## 🚢 Kubernetes & Cloud Native
- **`kubectl`**: CLI utama standar industri untuk berinteraksi dengan control-plane Kubernetes.
- **`kubernetes-helm`** (`helm`): Package manager (via Helm Charts) untuk mendeploy aplikasi ke Kubernetes.
- **`kustomize`**: Tool native k8s untuk template-free deklaratif manajemen Kubernetes manifests.
- **`k9s`**: Interface TUI (Terminal UI) modern untuk memonitoring serta menavigasi pods, services, dan resource k8s lainnya dengan praktis.
- **`kubectx`**: Utility CLI cepat yang difungsikan untuk pindah-pindah context dan namespace antar cluster (`kubectx` & `kubens`).
- **`stern`**: Advanced logging utility untuk tail log dari sekumpulan pod secara live streaming.

## 🔄 GitOps & Continuous Delivery
- **`argocd`**: Command-line interface yang merepresentasikan ekosistem Argo CD GitOps controller.
- **`fluxcd`** (`flux`): CLI tool inti untuk pipeline workflow dan bootstrap operasi GitOps keluarga Flux.

## 🏗️ Infrastructure as Code (IaC) & Automation
- **`terraform`**: Platform deklaratif untuk provision resource lintas cloud / environment (Hasicorp Terraform).
- **`ansible`**: Automation toolkit de-facto untuk IT provisioning, configuration management, dan deployment. Sudah otomatis *battery-included* menyediakan native CLI `ansible-playbook` dan `ansible-galaxy`.
- **`ansible-lint`**: Tool linter esensial dalam CI/CD untuk me-review syntax dan best-practices penulisan YAML playbook Ansible.

## ☁️ Cloud & Version Control
- **`google-cloud-sdk`** (`gcloud`): Official Toolkit dari Google Cloud Platform untuk manajemen resource GCP via CLI.
- **`gh`**: GitHub CLI, utility interaktif untuk mengelola repositori, issues, PRs, dan actions langsung dari terminal.

## 🔐 Encryption & Secrets Management
- **`gnupg`** (`gpg`): Implementasi standar untuk manajemen enkripsi/dekripsi kunci OpenPGP dan signing digital.
- **`age`**: Tool enkripsi modern, sederhana, sangat secure, yang lazim digunakan secara native maupun untuk GitOps workflow.
- **`sops`**: Secrets OPerationS, ekosistem editor dari Mozilla untuk manajemen variabel secret pada file `yaml`/`json`. Mensupport integrasi transparan dengan PGP, age, AWS/GCP KMS.

## 🤖 AI & LLM CLI Tools
- **`aichat`**: Universal AI CLI terminal yang sangat handal. Alat all-in-one ini mendukung integrasi dengan Gemini API, Anthropic Claude, OpenAI, dan deretan LLM lainnya langsung dari terminal.
- **`nodejs` / `npm`**: Disertakan secara esensial agar Anda bisa menginstall native *npm package* seperti rilisan resmi Anthropic Claude Code CLI (`npm install -g @anthropic-ai/claude-code`) dan Gemini CLI dari Google. Konfigurasi `NPM_CONFIG_PREFIX` ditangani otomatis secara aman (*seamless* di dalam `.npm-global`) agar bebas dari limitasi *read-only* Nix Store.

## 🐍 Scripting & Utilities Tools
- **`python3`**: Environment runtime language base Python 3.
- **`pip`**: Central package repository interactor untuk download lib Python lokal.
- **`pipx`**: Package runner handal untuk mengeksekusi aplikasi/CLI python dalam isolasinya masing-masing tanpa merusak global state system host.
- **`jq`**: JSON command-line streaming parser, slicer & processor yang sering diandalkan.
- **`yq`**: Serupa fungsionalnya dengan `jq` namun merupakan de-facto untuk format file konfigurasi DevOps: `yaml`, `xml`, dan `properties`.
- **`direnv`**: Environment tool untuk auto-load config dan variabel lingkungan saat berpindah direktori.

## 💻 Terminal & Developer Experience
- **`zsh`**: Z-Shell yang dimuat secara custom untuk shell environment isolasi ini.
- **`zsh-autosuggestions`**: Plugin memori untuk memunculkan shadow completion history as-you-type di command prompt terminal.
- **`zsh-syntax-highlighting`**: Validator live yang memberikan warna khusus pada command string Anda berdasarkan valid/tidaknya input.
- **`starship`**: CLI cross-shell prompt infografis yang berkinerja tinggi, informatif (menampilkan root info git branch, package status, dsb).
