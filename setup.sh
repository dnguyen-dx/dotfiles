#!/usr/bin/env bash
set -euo pipefail

BASHRC="$HOME/.bashrc"

###############################################################################
# Install mise and activate in .bashrc
###############################################################################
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
MISE_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/mise"
mkdir -p "$MISE_CONFIG_DIR"
ln -sf "$(pwd)/mise.toml" "$MISE_CONFIG_DIR/config.toml"

echo "Installing tools via mise..."
mise install

###############################################################################
# Add fish shell launch to .bashrc
###############################################################################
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

echo "Done. Open a new terminal or run: source ~/.bashrc"
