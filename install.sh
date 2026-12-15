#!/usr/bin/env bash

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.fiberdots-backup-$(date +%Y%m%d-%H%M%S)"

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

echo
echo "󰣇 FiberDOTS Installer"
echo "===================="
echo

if ! command -v pacman >/dev/null 2>&1; then
    echo -e "${RED}Este instalador está diseñado para Arch Linux.${NC}"
    exit 1
fi

echo "[1/8] Actualizando sistema..."
sudo pacman -Syu --noconfirm

echo "[2/8] Instalando paquetes de FiberDOTS..."
sudo pacman -S --needed --noconfirm \
    $(grep -Ev '^\s*(#|$)' "$REPO/packages-migueos.txt")

echo "[3/8] Creando backup..."
mkdir -p "$BACKUP/.config"
mkdir -p "$BACKUP/.local/bin"

for dir in hypr waybar rofi kitty swaync swayosd; do
    if [ -e "$HOME/.config/$dir" ]; then
        cp -a "$HOME/.config/$dir" "$BACKUP/.config/"
    fi
done

if [ -f "$HOME/.config/starship.toml" ]; then
    cp -a "$HOME/.config/starship.toml" "$BACKUP/.config/"
fi

if [ -f "$HOME/.zshrc" ]; then
    cp -a "$HOME/.zshrc" "$BACKUP/"
fi

echo "[4/8] Instalando configuraciones..."

mkdir -p "$HOME/.config"
mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/Pictures/Wallpapers"

cp -a "$REPO/home/.config/." "$HOME/.config/"
cp -a "$REPO/home/.local/bin/." "$HOME/.local/bin/"
cp -a "$REPO/home/Pictures/Wallpapers/." \
    "$HOME/Pictures/Wallpapers/"

if [ -f "$REPO/home/zshrc" ]; then
    cp "$REPO/home/zshrc" "$HOME/.zshrc"
fi

printf "%s\n" "$HOME/Pictures/Wallpapers/miku.jpg" > "$HOME/.config/migueos/current-wallpaper"
chmod +x "$HOME/.local/bin/"* 2>/dev/null || true

echo "[5/8] Instalando SDDM FiberDOTS..."

sudo mkdir -p /usr/share/sddm/themes/fiberdots
sudo cp -a "$REPO/system/sddm/theme/." \
    /usr/share/sddm/themes/fiberdots/

sudo mkdir -p /etc/sddm.conf.d
sudo cp "$REPO/system/sddm/10-theme.conf" \
    /etc/sddm.conf.d/10-theme.conf

sudo chown -R root:root /usr/share/sddm/themes/fiberdots

if [ -f /etc/sddm.conf ]; then
    sudo cp -a /etc/sddm.conf "/etc/sddm.conf.backup-$(date +%s)"
    sudo sed -i '/^[[:space:]]*Current[[:space:]]*=/d' /etc/sddm.conf
fi

echo "[6/8] Activando servicios..."

sudo systemctl enable NetworkManager.service
sudo systemctl enable bluetooth.service
sudo systemctl enable cups.service
sudo systemctl enable sddm.service

if systemctl list-unit-files | grep -q '^power-profiles-daemon.service'; then
    sudo systemctl enable power-profiles-daemon.service
fi

echo "[7/8] Configurando shell..."

if [ "$SHELL" != "/bin/zsh" ]; then
    chsh -s /bin/zsh "$USER"
fi

chown -R "$USER:$USER" \
    "$HOME/.config" \
    "$HOME/.local" \
    "$HOME/Pictures/Wallpapers"

echo "[8/8] Validando..."

if command -v hyprctl >/dev/null 2>&1 &&
   pgrep -x Hyprland >/dev/null 2>&1; then
    hyprctl configerrors || true
fi

echo
echo -e "${GREEN}󰣇 FiberDOTS instalado correctamente.${NC}"
echo
echo "Backup de la configuración anterior:"
echo "$BACKUP"
echo
echo "IMPORTANTE:"
echo "Los drivers gráficos NO se instalan automáticamente."
echo "Instálalos según el hardware de la máquina."
echo
echo "Cierra sesión o reinicia para aplicar todo."
