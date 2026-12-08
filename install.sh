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
# Instalar como paquete .deb nativo (mkasberg/ghostty-ubuntu), NO como snap:
# el snap trae su propio Mesa y no encuentra el driver NVIDIA del sistema, así
# que dibuja por software (llvmpipe) y satura todos los núcleos de la CPU.
# 1.3.1 es la última versión publicada para Ubuntu 24.04 (noble).
GHOSTTY_DEB_TAG="1.3.1-0-ppa2"
GHOSTTY_DEB="ghostty_1.3.1-0.ppa2_amd64_24.04.deb"
GHOSTTY_DEB_SHA256="478d440153ef544426418efc7d6d8901715359f452c46be29071901a94b8cd47"
if [[ ! -x /usr/bin/ghostty ]]; then
  echo "Instalando Ghostty (.deb nativo)…"
  tmp=$(mktemp -d)
  curl -fsSL -o "$tmp/$GHOSTTY_DEB" \
    "https://github.com/mkasberg/ghostty-ubuntu/releases/download/$GHOSTTY_DEB_TAG/$GHOSTTY_DEB"
  echo "$GHOSTTY_DEB_SHA256  $tmp/$GHOSTTY_DEB" | sha256sum -c -
  sudo apt-get install -y "$tmp/$GHOSTTY_DEB"
  rm -rf "$tmp"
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
  gsettings set "$schema.custom-keybinding:$path" command '/usr/bin/ghostty +new-window'
  gsettings set "$schema.custom-keybinding:$path" binding '<Control><Alt>t'
  echo "Atajo Ctrl+Alt+T → Ghostty ($path)"
}
set_terminal_shortcut

echo "Done."
