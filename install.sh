#!/usr/bin/env bash
#
# Dotfiles Installation Script
# Creates symlinks from home directory to dotfiles repo
#

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

backup_and_link() {
    local src="$1"
    local dest="$2"
    
    # Create parent directory if needed
    mkdir -p "$(dirname "$dest")"
    
    # If destination exists and is not a symlink, back it up
    if [[ -e "$dest" && ! -L "$dest" ]]; then
        mkdir -p "$BACKUP_DIR"
        log_warn "Backing up existing $dest to $BACKUP_DIR/"
        mv "$dest" "$BACKUP_DIR/"
    fi
    
    # Remove existing symlink if present
    if [[ -L "$dest" ]]; then
        rm "$dest"
    fi
    
    # Create symlink
    ln -s "$src" "$dest"
    log_success "Linked $dest -> $src"
}

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║              Altan's Dotfiles Installer                    ║"
echo "║                  CachyOS + Hyprland                        ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

log_info "Dotfiles directory: $DOTFILES_DIR"
echo ""

# Shell configs
log_info "Installing shell configurations..."
backup_and_link "$DOTFILES_DIR/shell/.bashrc" "$HOME/.bashrc"
backup_and_link "$DOTFILES_DIR/shell/.bash_profile" "$HOME/.bash_profile"
backup_and_link "$DOTFILES_DIR/shell/.zshrc" "$HOME/.zshrc"
backup_and_link "$DOTFILES_DIR/shell/.profile" "$HOME/.profile"

# Git config
log_info "Installing git configuration..."
backup_and_link "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"

# Fish shell
log_info "Installing fish configuration..."
backup_and_link "$DOTFILES_DIR/fish/config.fish" "$HOME/.config/fish/config.fish"

# Ghostty terminal
log_info "Installing ghostty configuration..."
backup_and_link "$DOTFILES_DIR/ghostty/config" "$HOME/.config/ghostty/config"

# Micro editor
log_info "Installing micro configuration..."
backup_and_link "$DOTFILES_DIR/micro/settings.json" "$HOME/.config/micro/settings.json"
backup_and_link "$DOTFILES_DIR/micro/bindings.json" "$HOME/.config/micro/bindings.json"
backup_and_link "$DOTFILES_DIR/micro/colorschemes" "$HOME/.config/micro/colorschemes"

# Hyprland and ecosystem
log_info "Installing Hyprland configuration..."
backup_and_link "$DOTFILES_DIR/hypr/hyprland.conf" "$HOME/.config/hypr/hyprland.conf"
backup_and_link "$DOTFILES_DIR/hypr/hyprpaper.conf" "$HOME/.config/hypr/hyprpaper.conf"
backup_and_link "$DOTFILES_DIR/hypr/hypridle.conf" "$HOME/.config/hypr/hypridle.conf"
backup_and_link "$DOTFILES_DIR/hypr/hyprlock.conf" "$HOME/.config/hypr/hyprlock.conf"
backup_and_link "$DOTFILES_DIR/hypr/hyprlauncher.conf" "$HOME/.config/hypr/hyprlauncher.conf"
backup_and_link "$DOTFILES_DIR/hypr/hyprtoolkit.conf" "$HOME/.config/hypr/hyprtoolkit.conf"
backup_and_link "$DOTFILES_DIR/hypr/screensaver" "$HOME/.config/hypr/screensaver"

# Waybar
log_info "Installing waybar configuration..."
backup_and_link "$DOTFILES_DIR/waybar/config" "$HOME/.config/waybar/config"
backup_and_link "$DOTFILES_DIR/waybar/style.css" "$HOME/.config/waybar/style.css"

# Mako notifications
log_info "Installing mako configuration..."
backup_and_link "$DOTFILES_DIR/mako/config" "$HOME/.config/mako/config"

# btop
log_info "Installing btop configuration..."
backup_and_link "$DOTFILES_DIR/btop/btop.conf" "$HOME/.config/btop/btop.conf"

# mise (runtime version manager)
log_info "Installing mise configuration..."
backup_and_link "$DOTFILES_DIR/mise/config.toml" "$HOME/.config/mise/config.toml"

# GitHub CLI
log_info "Installing gh configuration..."
backup_and_link "$DOTFILES_DIR/gh/config.yml" "$HOME/.config/gh/config.yml"

# k9s
log_info "Installing k9s configuration..."
backup_and_link "$DOTFILES_DIR/k9s/config.yaml" "$HOME/.config/k9s/config.yaml"

echo ""
log_success "Installation complete!"

if [[ -d "$BACKUP_DIR" ]]; then
    log_info "Backups saved to: $BACKUP_DIR"
fi

echo ""
echo "Note: You may need to restart your shell or log out/in for changes to take effect."
echo ""
