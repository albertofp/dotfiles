#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${HOME}/dotfiles"

# Homebrew
if ! command -v brew &>/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

# Packages
brew bundle --file="${DOTFILES_DIR}/Brewfile"

# Symlinks
link() { ln -sfn "$1" "$2"; }
mkdir -p "${HOME}/.config" "${HOME}/.ssh"

link "${DOTFILES_DIR}/.gitconfig"          "${HOME}/.gitconfig"
link "${DOTFILES_DIR}/.gitconfig-jet"      "${HOME}/.gitconfig-jet"
link "${DOTFILES_DIR}/.zshrc"              "${HOME}/.zshrc"
link "${DOTFILES_DIR}/.zshenv"             "${HOME}/.zshenv"
link "${DOTFILES_DIR}/.config/nvim"        "${HOME}/.config/nvim"
link "${DOTFILES_DIR}/.config/ghostty"     "${HOME}/.config/ghostty"
link "${DOTFILES_DIR}/.config/aerospace"   "${HOME}/.config/aerospace"
link "${DOTFILES_DIR}/.config/starship.toml" "${HOME}/.config/starship.toml"
link "${DOTFILES_DIR}/.config/tmux"        "${HOME}/.config/tmux"
link "${DOTFILES_DIR}/.ssh/config"         "${HOME}/.ssh/config"

# TPM — Tmux Plugin Manager
TPM_PATH="${HOME}/.tmux/plugins/tpm"
if [[ ! -d "${TPM_PATH}" ]]; then
  git clone https://github.com/tmux-plugins/tpm "${TPM_PATH}" --depth 1
fi

# macOS system defaults
bash "${DOTFILES_DIR}/macos-defaults.sh"

# Rust toolchain (after rustup is installed via Homebrew)
if command -v rustup &>/dev/null && ! rustup toolchain list | grep -q stable; then
  rustup toolchain install stable
fi

# Tools installed outside Homebrew:
# - acli: https://developer.atlassian.com/server/framework/atlassian-sdk/install-the-atlassian-sdk-on-a-linux-or-mac-system/

echo ""
echo "Done. Open a new terminal to apply changes."
echo "In tmux: press prefix + I to install TPM plugins."
