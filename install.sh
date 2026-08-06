#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/dnguyen-dx/dx-workstation-setup.git"
INSTALL_DIR="$HOME/.dx-workstation-setup"

###############################################################################
# Clone or update the repo
###############################################################################
if [ -d "$INSTALL_DIR" ]; then
    echo "Updating dx-workstation-setup..."
    git -C "$INSTALL_DIR" pull --ff-only
else
    echo "Cloning dx-workstation-setup..."
    git clone "$REPO_URL" "$INSTALL_DIR"
fi

###############################################################################
# Run setup
###############################################################################
cd "$INSTALL_DIR"
bash setup.sh
