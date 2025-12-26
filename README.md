# Altan's Dotfiles

Personal configuration files for my CachyOS + Hyprland setup.

## System Overview

- **OS**: CachyOS (Arch-based)
- **Window Manager**: Hyprland (Wayland)
- **Terminal**: Ghostty (GitLab Dark theme)
- **Shell**: Fish (with CachyOS config)
- **Editor**: Micro (Catppuccin Macchiato theme)
- **Status Bar**: Waybar
- **Notifications**: Mako
- **App Launcher**: Walker
- **System Monitor**: btop
- **Runtime Manager**: mise (Node 24, Python 3, Rust, Zig, Bun)

## Structure

```
dotfiles/
├── shell/              # Bash/Zsh/Profile configs
│   ├── .bashrc
│   ├── .bash_profile
│   ├── .zshrc
│   └── .profile
├── git/                # Git configuration
│   └── .gitconfig
├── fish/               # Fish shell
│   └── config.fish
├── ghostty/            # Ghostty terminal
│   └── config
├── micro/              # Micro editor
│   ├── settings.json
│   ├── bindings.json
│   └── colorschemes/   # Catppuccin themes
├── hypr/               # Hyprland ecosystem
│   ├── hyprland.conf   # Main WM config
│   ├── hyprpaper.conf  # Wallpaper
│   ├── hypridle.conf   # Idle management
│   ├── hyprlock.conf   # Lock screen
│   ├── hyprlauncher.conf
│   ├── hyprtoolkit.conf
│   └── screensaver/    # ASCII art screensaver
├── waybar/             # Status bar
│   ├── config
│   └── style.css
├── mako/               # Notifications
│   └── config
├── btop/               # System monitor
│   └── btop.conf
├── mise/               # Runtime version manager
│   └── config.toml
├── gh/                 # GitHub CLI
│   └── config.yml
├── k9s/                # Kubernetes TUI
│   └── config.yaml
├── setup.sh            # Package installation script
├── install.sh          # Symlink installation script
├── .gitignore
└── README.md
```

## Installation

### Fresh Install (new machine)

```bash
git clone https://github.com/StalkAltan/dotfiles.git ~/code/me/dotfiles
cd ~/code/me/dotfiles

# Install all required packages
./setup.sh

# Create symlinks for configs
./install.sh
```

### Existing Machine (configs only)

```bash
git clone https://github.com/StalkAltan/dotfiles.git ~/code/me/dotfiles
cd ~/code/me/dotfiles
./install.sh
```

### What the scripts do

**`setup.sh`** - Installs all required packages:
- Detects package manager (pacman/apt/dnf)
- Installs Hyprland ecosystem, Ghostty, Fish, Waybar, etc.
- Installs mise and configures runtimes (Node, Python, Rust, Zig, Bun)
- Sets up fonts, dev tools, and system utilities

**`install.sh`** - Creates symlinks:
- Links dotfiles from repo to home directory
- Backs up existing configs to `~/.dotfiles-backup-<timestamp>/`

## Key Bindings (Hyprland)

| Binding | Action |
|---------|--------|
| `Super + Return` | Open terminal (Ghostty) |
| `Super + Space` | App launcher (Walker) |
| `Super + W` | Close window |
| `Super + E` | File manager (Dolphin) |
| `Super + V` | Toggle floating |
| `Super + 1-0` | Switch workspace |
| `Super + Shift + 1-0` | Move window to workspace |
| `Super + Shift + T` | Open btop |
| `Super + Shift + D` | Open lazydocker |
| `Super + Shift + B` | Open Chromium |
| `Super + Shift + /` | Open 1Password |
| `Super + Alt + Space` | Power menu |
| `Print` | Screenshot menu |

## Dependencies

All dependencies are installed automatically by `setup.sh`. Here's what gets installed:

### Pacman (official repos)
```
hyprland hyprpaper hypridle hyprlock xdg-desktop-portal-hyprland
waybar mako dolphin brightnessctl playerctl wireplumber
pipewire pipewire-pulse pavucontrol polkit-kde-agent
grim slurp wl-clipboard cliphist
fish bash zsh micro vim neovim
btop htop docker docker-compose kubectl k9s github-cli
ttf-jetbrains-mono-nerd ttf-font-awesome noto-fonts noto-fonts-emoji
qt5-wayland qt6-wayland base-devel git curl wget unzip
```

### AUR (via yay/paru)
```
ghostty walker hyprpicker elephant bluetui lazydocker
```

### mise-managed runtimes
```
node@24 python@3 rust@latest zig@latest bun@latest
```

## Themes

- **Terminal**: GitLab Dark
- **Editor**: Catppuccin Macchiato
- **Waybar**: Tokyo Night inspired (#1a1b26)
- **Hyprland borders**: Cyan/Green gradient

## Notes

- Fish auto-starts Hyprland on TTY1
- mise manages Node, Python, Rust, Zig, and Bun versions
- Screensaver activates after 10 minutes of idle
- Display turns off after ~1 hour
