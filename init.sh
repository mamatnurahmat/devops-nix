#!/usr/bin/env bash

set -e

echo "🔍 Checking Nix installation..."

if ! command -v nix &> /dev/null; then
    echo "⚙️  Nix tidak ditemukan. Memulai instalasi Nix..."
    # Install Nix (Single-user installation, atau ganti --daemon untuk multi-user)
    sh <(curl -L https://nixos.org/nix/install) --no-daemon
    
    echo "⚙️  Me-load Nix environment..."
    if [ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
        source "$HOME/.nix-profile/etc/profile.d/nix.sh"
    elif [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
        source '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
    fi
else
    echo "✅ Nix sudah terinstall."
fi

echo "🔍 Checking Flakes support..."
mkdir -p ~/.config/nix
if ! grep -q "experimental-features" ~/.config/nix/nix.conf 2>/dev/null; then
    echo "⚙️  Mengaktifkan fitur Nix Command dan Flakes..."
    echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
    echo "✅ Flakes berhasil diaktifkan."
else
    echo "✅ Nix Flakes sudah aktif."
fi

# Pastikan eksekusi berjalan di direktori script ini
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
cd "$DIR"

echo "🚀 Masuk ke dalam environment Nix DevOps..."
exec nix develop
