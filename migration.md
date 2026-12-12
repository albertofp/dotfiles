# Nix → Homebrew Migration

## 1. Remove nix-homebrew marker files

nix-homebrew leaves marker files that break cask installs. Remove them first:

```bash
sudo rm -rf /opt/homebrew/.managed_by_nix_darwin /opt/homebrew/Library/.homebrew-is-managed-by-nix
```

## 2. Install packages via Homebrew

```bash
cd ~/dotfiles
brew bundle
```

If individual casks fail with "already an App at ...", force-install to register them with Homebrew:

```bash
brew install --cask --force <cask-name>
```

> **gcloud CLI:** The cask is broken in current Homebrew (deprecated `run` DSL). Install manually instead (see step 8).

## 3. Set up symlinks and TPM

Run the symlink setup manually rather than via `install.sh` to avoid the brew bundle re-run and sudo prompts:

```bash
DOTFILES_DIR="$HOME/dotfiles"
link() { ln -sfn "$1" "$2"; }
mkdir -p "${HOME}/.config" "${HOME}/.ssh"

link "${DOTFILES_DIR}/.gitconfig"            "${HOME}/.gitconfig"
link "${DOTFILES_DIR}/.gitconfig-jet"        "${HOME}/.gitconfig-jet"
link "${DOTFILES_DIR}/.zshrc"                "${HOME}/.zshrc"
link "${DOTFILES_DIR}/.zshenv"               "${HOME}/.zshenv"
link "${DOTFILES_DIR}/.config/nvim"          "${HOME}/.config/nvim"
link "${DOTFILES_DIR}/.config/ghostty"       "${HOME}/.config/ghostty"
link "${DOTFILES_DIR}/.config/aerospace"     "${HOME}/.config/aerospace"
link "${DOTFILES_DIR}/.config/starship.toml" "${HOME}/.config/starship.toml"
link "${DOTFILES_DIR}/.ssh/config"           "${HOME}/.ssh/config"
```

For tmux, do **not** pre-create the directory — symlink the whole dir:

```bash
rm -rf "${HOME}/.config/tmux"
ln -sfn "${DOTFILES_DIR}/.config/tmux" "${HOME}/.config/tmux"
```

Clone TPM:

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm --depth 1
```

## 4. Migrate secrets

Decrypt using `id_home_github` (not `id_ed25519` — wrong key):

```bash
mkdir -p ~/.local/secrets
age --decrypt -i ~/.ssh/id_home_github ~/dotfiles/secrets/shell-secrets.age > ~/.local/secrets/shell-secrets
chmod 600 ~/.local/secrets/shell-secrets
```

## 5. Uninstall Nix

This is a standard multi-user macOS Nix install (not Determinate Systems). Run the following in an interactive terminal with sudo access:

```bash
# Unload and remove LaunchDaemons
sudo launchctl unload /Library/LaunchDaemons/org.nixos.nix-daemon.plist
sudo launchctl unload /Library/LaunchDaemons/org.nixos.darwin-store.plist
sudo launchctl unload /Library/LaunchDaemons/org.nixos.activate-system.plist
sudo rm /Library/LaunchDaemons/org.nixos.nix-daemon.plist \
        /Library/LaunchDaemons/org.nixos.darwin-store.plist \
        /Library/LaunchDaemons/org.nixos.activate-system.plist

# Remove the Nix APFS volume
sudo diskutil apfs deleteVolume /nix

# Remove mount entries
sudo sed -i '' '/^nix/d' /etc/synthetic.conf
sudo sed -i '' '/nix/d' /etc/fstab
```

**Reboot** after this step.

## 6. Re-run symlinks after reboot

After reboot the Nix store is gone and all home-manager symlinks are dangling. Re-run the symlink commands from step 3.

Also remove any leftover dangling nix symlinks:

```bash
# Remove old nix-managed tmux config if it exists
rm -f ~/.tmux.conf
```

## 7. Apply macOS system defaults

```bash
sudo bash ~/dotfiles/macos-defaults.sh
```

## 8. Manual installs

**gcloud CLI:**
```bash
curl https://sdk.cloud.google.com | bash
```

**Rust toolchain** (after `rustup` is installed via Homebrew):
```bash
rustup-init -y
```

## 9. Finish tmux setup

Open tmux and press `prefix + I` to install resurrect and continuum via TPM.

If the status bar appears at the bottom, source the config in the running session:
```bash
tmux source-file ~/.config/tmux/tmux.conf
```

## 10. Verify

```bash
which nvim        # → /opt/homebrew/bin/nvim
which kubectl     # → /opt/homebrew/bin/kubectl
starship --version
tmux -V
```
