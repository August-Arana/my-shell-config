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
link "ghostty/config"                    "$HOME/.config/ghostty/config"
link "ghostty/systemd/app-com.mitchellh.ghostty.service" "$HOME/.config/systemd/user/app-com.mitchellh.ghostty.service"
link "ghostty/dbus/com.mitchellh.ghostty.service"        "$HOME/.local/share/dbus-1/services/com.mitchellh.ghostty.service"

# --- Ghostty ------------------------------------------------------------------
# Instalar (snap, el método recomendado por Ghostty para Ubuntu).
if [[ ! -x /snap/bin/ghostty ]]; then
  echo "Instalando Ghostty (snap)…"
  sudo snap install ghostty --classic
fi

# Servicio residente: Ghostty arranca con la sesión sin abrir ventana, así
# Ctrl+Alt+T abre una al instante. Si ya hay un Ghostty corriendo (dueño del
# nombre en D-Bus) no se lo arranca ahora: queda activado para el próximo login.
systemctl --user daemon-reload
systemctl --user enable app-com.mitchellh.ghostty.service
if ! busctl --user status com.mitchellh.ghostty &>/dev/null; then
  systemctl --user start app-com.mitchellh.ghostty.service
fi

# Atajo de GNOME: Ctrl+Alt+T → nueva ventana de Ghostty. Reutiliza la entrada
# que ya tenga Ctrl+Alt+T (antes era Alacritty) o crea una nueva.
set_terminal_shortcut() {
  command -v gsettings &>/dev/null || return 0
  local schema=org.gnome.settings-daemon.plugins.media-keys
  local base=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings
  local list path="" p
  list=$(gsettings get "$schema" custom-keybindings)
  for p in $(tr -d "[],'" <<<"${list#@as }"); do
    # <Primary> y <Control> son la misma tecla para GNOME.
    if [[ $(gsettings get "$schema.custom-keybinding:$p" binding) =~ ^\'\<(Control|Primary)\>\<Alt\>[tT]\'$ ]]; then
      path=$p
    fi
  done
  if [[ -z $path ]]; then
    path="$base/ghostty/"
    if [[ $list == "@as []" ]]; then list="['$path']"; else list="${list%]}, '$path']"; fi
    gsettings set "$schema" custom-keybindings "$list"
  fi
  gsettings set "$schema.custom-keybinding:$path" name 'Ghostty'
  gsettings set "$schema.custom-keybinding:$path" command '/snap/bin/ghostty +new-window'
  gsettings set "$schema.custom-keybinding:$path" binding '<Control><Alt>t'
  echo "Atajo Ctrl+Alt+T → Ghostty ($path)"
}
set_terminal_shortcut

echo "Done."
