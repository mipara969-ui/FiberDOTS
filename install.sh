#!/usr/bin/env bash

set -e

REPO="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.migueos-backup-$(date +%Y%m%d-%H%M%S)"

echo
echo "󰣇 MigueOS Installer"
echo "===================="
echo

echo "[1/5] Creando respaldo en:"
echo "$BACKUP"

mkdir -p "$BACKUP/.config"
mkdir -p "$BACKUP/.local/bin"

for dir in hypr waybar rofi kitty swaync swayosd; do
    if [ -e "$HOME/.config/$dir" ]; then
        cp -a "$HOME/.config/$dir" "$BACKUP/.config/"
    fi
done

if [ -e "$HOME/.config/starship.toml" ]; then
    cp -a "$HOME/.config/starship.toml" "$BACKUP/.config/"
fi

if [ -e "$HOME/.zshrc" ]; then
    cp -a "$HOME/.zshrc" "$BACKUP/"
fi

echo "[2/5] Restaurando configuraciones..."

mkdir -p "$HOME/.config"
mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/Pictures/Wallpapers"

cp -a "$REPO/home/.config/." "$HOME/.config/"
cp -a "$REPO/home/.local/bin/." "$HOME/.local/bin/"
cp -a "$REPO/home/Pictures/Wallpapers/." "$HOME/Pictures/Wallpapers/"

if [ -f "$REPO/home/zshrc" ]; then
    cp "$REPO/home/zshrc" "$HOME/.zshrc"
fi

chmod +x "$HOME/.local/bin/"* 2>/dev/null || true

echo "[3/5] Instalando tema SDDM..."

sudo mkdir -p /usr/share/sddm/themes/migueos
sudo cp -a "$REPO/system/sddm/theme/." \
    /usr/share/sddm/themes/migueos/

sudo mkdir -p /etc/sddm.conf.d
sudo cp "$REPO/system/sddm/10-theme.conf" \
    /etc/sddm.conf.d/10-theme.conf

echo "[4/5] Permisos..."

chown -R "$USER:$USER" \
    "$HOME/.config" \
    "$HOME/.local" \
    "$HOME/Pictures/Wallpapers"

echo "[5/5] Terminado."

echo
echo "󰣇 MigueOS restaurado."
echo "Backup anterior:"
echo "$BACKUP"
echo
echo "Cierra sesión y vuelve a entrar para aplicar todo."
