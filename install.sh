#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"

echo "Installing packages..."
sudo pacman -Syu --needed - < packages.txt

if ! command -v yay >/dev/null; then
    sudo pacman -S --needed git base-devel
    tmp=$(mktemp -d)
    git clone https://aur.archlinux.org/yay.git "$tmp/yay"
    (cd "$tmp/yay" && makepkg -si)
fi

echo "Installing AUR packages..."
yay -S --needed - < aur-packages.txt

backup="$HOME/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup" "$HOME/.config"

echo "Restoring configurations..."

for item in hypr waybar kitty rofi mako nvim waypaper starship.toml; do
    if [ -e "$HOME/.config/$item" ]; then
        cp -a "$HOME/.config/$item" "$backup/"
    fi
    cp -r "$item" "$HOME/.config/"
done

if [ -f "$HOME/.bashrc" ]; then
    cp "$HOME/.bashrc" "$backup/"
fi

cp .bashrc "$HOME/.bashrc"

echo "Installation complete!"
echo "Backup: $backup"
