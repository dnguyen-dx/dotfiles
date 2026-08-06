#!/usr/bin/env bash
set -euo pipefail

BASHRC="$HOME/.bashrc"

step() { printf '\033[1;34m=>\033[0m \033[1m%s\033[0m\n\n' "$1"; }
log()  { printf '   \033[2m-> %s\033[0m\n\n' "$1"; }
run()  { "$@" 2>&1 | sed 's/^/   /'; echo; }

###############################################################################
# Install mise and activate in .bashrc
###############################################################################
echo
step "Installing mise"
if ! command -v mise &>/dev/null; then
    log "Downloading mise..."
    curl -fsSL https://mise.jdx.dev/install.sh | sh 2>&1 | sed 's/^/   /'; echo
else
    log "mise already installed"
fi

if ! grep -qF "# >>> dx-workstation-setup >>>" "$BASHRC"; then
    cat >> "$BASHRC" << 'BLOCK'

# >>> dx-workstation-setup >>>
source <(~/.local/bin/mise activate bash)
# <<< dx-workstation-setup <<<
BLOCK
    log "Added mise activation to .bashrc"
else
    log ".bashrc already configured"
fi

log "Sourcing .bashrc..."
source "$BASHRC"

###############################################################################
# Install tools globally
###############################################################################
step "Installing tools via mise"
MISE_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/mise"
mkdir -p "$MISE_CONFIG_DIR"
log "Symlinking mise.toml to $MISE_CONFIG_DIR/config.toml"
ln -sf "$(pwd)/mise.toml" "$MISE_CONFIG_DIR/config.toml"

log "Running mise install..."
run mise install

###############################################################################
# Neovim config
###############################################################################
step "Setting up neovim config"
NVIM_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
NVIM_CONFIG_REPO="https://github.com/0x6475796e6861/neovim-config.git"
if [ -d "$NVIM_CONFIG_DIR" ]; then
    log "Updating existing config..."
    run git -C "$NVIM_CONFIG_DIR" pull --ff-only
else
    log "Cloning neovim-config..."
    run git clone "$NVIM_CONFIG_REPO" "$NVIM_CONFIG_DIR"
fi

###############################################################################
# Tmux config (via byobu)
###############################################################################
step "Setting up tmux config for byobu"
TMUX_CONFIG_DIR="$HOME/.tmux-config"
TMUX_CONFIG_REPO="https://github.com/0x6475796e6861/tmux-config.git"
if [ -d "$TMUX_CONFIG_DIR" ]; then
    log "Updating existing config..."
    run git -C "$TMUX_CONFIG_DIR" pull --ff-only
else
    log "Cloning tmux-config..."
    run git clone "$TMUX_CONFIG_REPO" "$TMUX_CONFIG_DIR"
fi
mkdir -p "$HOME/.byobu"
log "Symlinking tmux.conf to ~/.byobu/.tmux.conf"
ln -sf "$TMUX_CONFIG_DIR/tmux.conf" "$HOME/.byobu/.tmux.conf"
log "Symlinking keybindings.tmux to ~/.byobu/keybindings.tmux"
ln -sf "$(pwd)/byobu/keybindings.tmux" "$HOME/.byobu/keybindings.tmux"
if [ -n "${TMUX:-}" ]; then
    log "Reloading tmux config..."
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
    log "Added fish activation to .bashrc"
else
    log ".bashrc already configured"
fi

step "Done — open a new terminal or run: source ~/.bashrc"
