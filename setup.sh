#!/usr/bin/env bash
set -euo pipefail

BASHRC="$HOME/.bashrc"

step() { printf '\n\033[1;34m==>\033[0m \033[1m%s\033[0m\n\n' "$1"; }

###############################################################################
# Install mise and activate in .bashrc
###############################################################################
step "Installing mise"
if ! command -v mise &>/dev/null; then
    echo "Installing mise..."
    curl -fsSL https://mise.jdx.dev/install.sh | sh
fi

if ! grep -qF "# >>> dx-workstation-setup >>>" "$BASHRC"; then
    cat >> "$BASHRC" << 'BLOCK'

# >>> dx-workstation-setup >>>
source <(~/.local/bin/mise activate bash)
# <<< dx-workstation-setup <<<
BLOCK
    echo "Added mise activation to $BASHRC"
fi

source "$BASHRC"

###############################################################################
# Install tools globally
###############################################################################
step "Installing tools via mise"
MISE_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/mise"
mkdir -p "$MISE_CONFIG_DIR"
ln -sf "$(pwd)/mise.toml" "$MISE_CONFIG_DIR/config.toml"

mise install

###############################################################################
# Neovim config
###############################################################################
step "Setting up neovim config"
NVIM_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
NVIM_CONFIG_REPO="https://github.com/0x6475796e6861/neovim-config.git"
if [ -d "$NVIM_CONFIG_DIR" ]; then
    git -C "$NVIM_CONFIG_DIR" pull --ff-only
else
    git clone "$NVIM_CONFIG_REPO" "$NVIM_CONFIG_DIR"
fi

###############################################################################
# Tmux config (via byobu)
###############################################################################
step "Setting up tmux config for byobu"
TMUX_CONFIG_DIR="$HOME/.tmux-config"
TMUX_CONFIG_REPO="https://github.com/0x6475796e6861/tmux-config.git"
if [ -d "$TMUX_CONFIG_DIR" ]; then
    git -C "$TMUX_CONFIG_DIR" pull --ff-only
else
    git clone "$TMUX_CONFIG_REPO" "$TMUX_CONFIG_DIR"
fi
mkdir -p "$HOME/.byobu"
ln -sf "$TMUX_CONFIG_DIR/tmux.conf" "$HOME/.byobu/.tmux.conf"
ln -sf "$(pwd)/byobu/keybindings.tmux" "$HOME/.byobu/keybindings.tmux"
if [ -n "${TMUX:-}" ]; then
    tmux source-file /usr/share/byobu/profiles/tmuxrc
fi

###############################################################################
# Add fish shell launch to .bashrc
###############################################################################
step "Configuring fish shell"
if ! grep -qF "# >>> dx-workstation-setup-fish >>>" "$BASHRC"; then
    cat >> "$BASHRC" << 'BLOCK'

# >>> dx-workstation-setup-fish >>>
# Launch fish for interactive sessions (keeps bash as login shell for safety)
if [[ $- == *i* ]] && command -v fish &>/dev/null; then
    exec fish
fi
# <<< dx-workstation-setup-fish <<<
BLOCK
    echo "Added fish activation to $BASHRC"
fi

step "Done — open a new terminal or run: source ~/.bashrc"
