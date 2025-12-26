#!/usr/bin/env bash
#
# Dotfiles Setup Script
# Installs all required packages for the CachyOS + Hyprland setup
#

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_section() { echo -e "\n${CYAN}══════════════════════════════════════════════════════════════${NC}"; echo -e "${CYAN}  $1${NC}"; echo -e "${CYAN}══════════════════════════════════════════════════════════════${NC}\n"; }

# Check if running as root (we don't want that)
if [[ $EUID -eq 0 ]]; then
    log_error "Please don't run this script as root. It will ask for sudo when needed."
    exit 1
fi

# Detect package manager
detect_package_manager() {
    if command -v pacman &> /dev/null; then
        echo "pacman"
    elif command -v apt &> /dev/null; then
        echo "apt"
    elif command -v dnf &> /dev/null; then
        echo "dnf"
    else
        echo "unknown"
    fi
}

# Detect AUR helper
detect_aur_helper() {
    if command -v yay &> /dev/null; then
        echo "yay"
    elif command -v paru &> /dev/null; then
        echo "paru"
    else
        echo "none"
    fi
}

# Check if package is installed
is_installed() {
    local pkg="$1"
    case "$PKG_MANAGER" in
        pacman)
            pacman -Qi "$pkg" &> /dev/null
            ;;
        apt)
            dpkg -l "$pkg" 2>/dev/null | grep -q "^ii"
            ;;
        dnf)
            dnf list installed "$pkg" &> /dev/null
            ;;
    esac
}

# Install packages with pacman
install_pacman() {
    local packages=("$@")
    local to_install=()
    
    for pkg in "${packages[@]}"; do
        if ! is_installed "$pkg"; then
            to_install+=("$pkg")
        else
            log_success "$pkg already installed"
        fi
    done
    
    if [[ ${#to_install[@]} -gt 0 ]]; then
        log_info "Installing: ${to_install[*]}"
        sudo pacman -S --needed --noconfirm "${to_install[@]}"
    fi
}

# Install AUR packages
install_aur() {
    local packages=("$@")
    local to_install=()
    
    if [[ "$AUR_HELPER" == "none" ]]; then
        log_warn "No AUR helper found. Skipping AUR packages: ${packages[*]}"
        log_info "Install yay or paru first, then re-run this script"
        return
    fi
    
    for pkg in "${packages[@]}"; do
        if ! is_installed "$pkg"; then
            to_install+=("$pkg")
        else
            log_success "$pkg already installed (AUR)"
        fi
    done
    
    if [[ ${#to_install[@]} -gt 0 ]]; then
        log_info "Installing from AUR: ${to_install[*]}"
        $AUR_HELPER -S --needed --noconfirm "${to_install[@]}"
    fi
}

# Install mise and its managed tools
install_mise_tools() {
    if ! command -v mise &> /dev/null; then
        log_info "Installing mise..."
        curl https://mise.run | sh
        export PATH="$HOME/.local/bin:$PATH"
    else
        log_success "mise already installed"
    fi
    
    log_info "Installing mise-managed tools (node, python, rust, zig, bun)..."
    mise install --yes
}

# Install GitHub CLI
install_gh() {
    if command -v gh &> /dev/null; then
        log_success "GitHub CLI already installed"
        return
    fi
    
    case "$PKG_MANAGER" in
        pacman)
            install_pacman github-cli
            ;;
        apt)
            log_info "Installing GitHub CLI..."
            curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
            echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
            sudo apt update
            sudo apt install gh -y
            ;;
        dnf)
            sudo dnf install gh -y
            ;;
    esac
}

# Install Ghostty (may need special handling)
install_ghostty() {
    if command -v ghostty &> /dev/null; then
        log_success "Ghostty already installed"
        return
    fi
    
    case "$PKG_MANAGER" in
        pacman)
            # Try official repos first, then AUR
            if pacman -Ss "^ghostty$" &> /dev/null; then
                install_pacman ghostty
            else
                install_aur ghostty
            fi
            ;;
        *)
            log_warn "Ghostty installation not automated for this distro"
            log_info "Visit https://ghostty.org for installation instructions"
            ;;
    esac
}

# Install lazydocker
install_lazydocker() {
    if command -v lazydocker &> /dev/null; then
        log_success "lazydocker already installed"
        return
    fi
    
    case "$PKG_MANAGER" in
        pacman)
            install_aur lazydocker
            ;;
        *)
            log_info "Installing lazydocker..."
            curl https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash
            ;;
    esac
}

# Install k9s
install_k9s() {
    if command -v k9s &> /dev/null; then
        log_success "k9s already installed"
        return
    fi
    
    case "$PKG_MANAGER" in
        pacman)
            install_pacman k9s
            ;;
        apt)
            # Install via snap or binary
            if command -v snap &> /dev/null; then
                sudo snap install k9s
            else
                log_info "Installing k9s from GitHub releases..."
                K9S_VERSION=$(curl -s https://api.github.com/repos/derailed/k9s/releases/latest | grep tag_name | cut -d '"' -f 4)
                curl -sLO "https://github.com/derailed/k9s/releases/download/${K9S_VERSION}/k9s_Linux_amd64.tar.gz"
                tar xzf k9s_Linux_amd64.tar.gz k9s
                sudo mv k9s /usr/local/bin/
                rm k9s_Linux_amd64.tar.gz
            fi
            ;;
        dnf)
            sudo dnf install k9s -y
            ;;
    esac
}

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║              Altan's Dotfiles Setup                        ║"
echo "║           Package Installation Script                      ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

PKG_MANAGER=$(detect_package_manager)
AUR_HELPER=$(detect_aur_helper)

log_info "Detected package manager: $PKG_MANAGER"
log_info "Detected AUR helper: $AUR_HELPER"

if [[ "$PKG_MANAGER" == "unknown" ]]; then
    log_error "Unsupported package manager. This script supports pacman, apt, and dnf."
    exit 1
fi

# ============================================================================
# CORE SYSTEM PACKAGES
# ============================================================================

log_section "Core System Packages"

if [[ "$PKG_MANAGER" == "pacman" ]]; then
    install_pacman \
        base-devel \
        git \
        curl \
        wget \
        unzip
fi

# ============================================================================
# HYPRLAND & WAYLAND
# ============================================================================

log_section "Hyprland & Wayland"

if [[ "$PKG_MANAGER" == "pacman" ]]; then
    install_pacman \
        hyprland \
        hyprpaper \
        hypridle \
        hyprlock \
        xdg-desktop-portal-hyprland \
        qt5-wayland \
        qt6-wayland
    
    # AUR packages for Hyprland ecosystem
    install_aur \
        hyprpicker \
        walker
fi

# ============================================================================
# TERMINAL & SHELL
# ============================================================================

log_section "Terminal & Shell"

install_ghostty

if [[ "$PKG_MANAGER" == "pacman" ]]; then
    install_pacman \
        fish \
        bash \
        zsh
fi

# ============================================================================
# DESKTOP ENVIRONMENT UTILS
# ============================================================================

log_section "Desktop Environment Utilities"

if [[ "$PKG_MANAGER" == "pacman" ]]; then
    install_pacman \
        waybar \
        mako \
        dolphin \
        brightnessctl \
        playerctl \
        wireplumber \
        pipewire \
        pipewire-pulse \
        pavucontrol \
        polkit-kde-agent \
        grim \
        slurp \
        wl-clipboard \
        cliphist
    
    # AUR packages
    install_aur \
        elephant
fi

# ============================================================================
# EDITORS
# ============================================================================

log_section "Editors"

if [[ "$PKG_MANAGER" == "pacman" ]]; then
    install_pacman \
        micro \
        vim \
        neovim
fi

# ============================================================================
# SYSTEM MONITORING & TUI TOOLS
# ============================================================================

log_section "System Monitoring & TUI Tools"

if [[ "$PKG_MANAGER" == "pacman" ]]; then
    install_pacman \
        btop \
        htop
    
    install_aur \
        bluetui
fi

install_lazydocker
install_k9s

# ============================================================================
# DEVELOPMENT TOOLS
# ============================================================================

log_section "Development Tools"

install_gh

if [[ "$PKG_MANAGER" == "pacman" ]]; then
    install_pacman \
        docker \
        docker-compose \
        kubectl
fi

# ============================================================================
# FONTS
# ============================================================================

log_section "Fonts"

if [[ "$PKG_MANAGER" == "pacman" ]]; then
    install_pacman \
        ttf-jetbrains-mono-nerd \
        ttf-font-awesome \
        noto-fonts \
        noto-fonts-emoji
fi

# ============================================================================
# MISE & RUNTIME TOOLS
# ============================================================================

log_section "mise & Runtime Tools"

install_mise_tools

# ============================================================================
# OPTIONAL: BROWSERS & APPS
# ============================================================================

log_section "Optional Applications"

if [[ "$PKG_MANAGER" == "pacman" ]]; then
    # These are optional - uncomment if needed
    # install_pacman chromium firefox
    # install_aur 1password
    log_info "Skipping optional apps (chromium, firefox, 1password)"
    log_info "Uncomment in setup.sh if you want them installed"
fi

# ============================================================================
# POST-INSTALL
# ============================================================================

log_section "Post-Installation"

# Enable docker service
if command -v docker &> /dev/null; then
    if ! systemctl is-enabled docker &> /dev/null; then
        log_info "Enabling docker service..."
        sudo systemctl enable docker
    fi
    
    # Add user to docker group
    if ! groups | grep -q docker; then
        log_info "Adding $USER to docker group..."
        sudo usermod -aG docker "$USER"
        log_warn "You'll need to log out and back in for docker group to take effect"
    fi
fi

# ============================================================================
# SUMMARY
# ============================================================================

echo ""
log_section "Installation Complete!"

echo "Installed components:"
echo "  - Hyprland + ecosystem (hyprpaper, hypridle, hyprlock)"
echo "  - Ghostty terminal"
echo "  - Fish shell"
echo "  - Waybar + Mako"
echo "  - Micro editor + Catppuccin themes"
echo "  - btop, lazydocker, k9s"
echo "  - mise (with node, python, rust, zig, bun)"
echo "  - GitHub CLI"
echo "  - JetBrainsMono Nerd Font"
echo ""

log_info "Next steps:"
echo "  1. Run ./install.sh to symlink dotfiles"
echo "  2. Log out and back in for all changes to take effect"
echo "  3. Start Hyprland from TTY with 'Hyprland' command"
echo ""

if [[ "$AUR_HELPER" == "none" ]]; then
    log_warn "Some packages were skipped because no AUR helper was found."
    log_info "Install yay: git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si"
fi
