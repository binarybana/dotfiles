#!/bin/sh
# Minimal install script for Fly.io Sprite VM (Ubuntu 25.10)
# Usage: curl https://blob.bask.day/install.sh | sh
set -eu

echo "==> Setting up locale..."
echo 'en_US.UTF-8 UTF-8' | sudo tee -a /etc/locale.gen >/dev/null
sudo locale-gen

echo "==> Installing mise..."
curl -fsSL https://mise.run | sh

echo "==> Installing tools via mise..."
export PATH="$HOME/.local/bin:$PATH"
mise use -g helix jj zellij direnv ripgrep eza starship atuin

# echo "==> Installing Tailscale..."
# if command -v tailscale >/dev/null 2>&1; then
#     echo "Tailscale already installed, skipping..."
# else
#     curl -fsSL https://tailscale.com/install.sh | sh
# fi

echo "==> Configuring mise for bash (for Claude)..."
if ! grep -q 'mise activate bash' "$HOME/.bashrc" 2>/dev/null; then
    echo 'eval "$($HOME/.local/bin/mise activate bash)"' >> "$HOME/.bashrc"
fi

echo "==> Setting up homeshick..."
if [ ! -d "$HOME/.homesick/repos/homeshick" ]; then
    # Using fork for this ubuntu 25.10 bug - https://github.com/andsens/homeshick/issues/231
    git clone https://github.com/chrisguidry/homeshick "$HOME/.homesick/repos/homeshick"
fi

echo "==> Cloning dotfiles..."
. "$HOME/.homesick/repos/homeshick/homeshick.sh"
if [ ! -d "$HOME/.homesick/repos/dotfiles" ]; then
    homeshick clone -b https://github.com/binarybana/dotfiles.git
fi
homeshick link -fb dotfiles

# echo "==> Setting fish as default shell..."
# sudo chsh "$(id -un)" --shell /usr/bin/fish

echo "==> Done! Start a new shell or run 'fish' to begin."
echo "    Verify with: mise doctor && hx --version && jj --version && claude --version"
# echo "    To connect Tailscale: sudo tailscale up --ssh"
