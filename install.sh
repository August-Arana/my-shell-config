#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link() {
  local src="$DOTFILES_DIR/$1"
  local dst="$2"

  mkdir -p "$(dirname "$dst")"

  if [[ -e "$dst" && ! -L "$dst" ]]; then
    echo "Backing up existing $dst → ${dst}.bak"
    mv "$dst" "${dst}.bak"
  fi

  ln -sfn "$src" "$dst"
  echo "Linked $dst → $src"
}

link "zsh/.zshrc"                        "$HOME/.zshrc"
link "zsh/shell/aliases.zsh"             "$HOME/.config/shell/aliases.zsh"
link "zsh/shell/functions.zsh"           "$HOME/.config/shell/functions.zsh"
link "starship.toml"                     "$HOME/.config/starship.toml"
link "alacritty/alacritty.toml"          "$HOME/.config/alacritty/alacritty.toml"

echo "Done."
