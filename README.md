# dotfiles — configuración de la terminal

Configuración de shell y terminal. `install.sh` enlaza cada archivo a su lugar
(los existentes que no sean symlinks se guardan como `.bak`) y deja Ghostty
instalado y configurado.

```bash
./install.sh
```

| Archivo | Destino |
|---|---|
| `zsh/.zshrc` | `~/.zshrc` |
| `zsh/shell/aliases.zsh`, `functions.zsh` | `~/.config/shell/` |
| `starship.toml` | `~/.config/starship.toml` |
| `alacritty/alacritty.toml` | `~/.config/alacritty/alacritty.toml` |
| `ghostty/config` | `~/.config/ghostty/config` |
| `ghostty/systemd/app-com.mitchellh.ghostty.service` | `~/.config/systemd/user/` |
| `ghostty/dbus/com.mitchellh.ghostty.service` | `~/.local/share/dbus-1/services/` |

## Ghostty (terminal principal)

Pasé de Alacritty a Ghostty porque soporta el protocolo de imágenes de kitty:
Neovim puede mostrar imágenes y PDFs (Snacks.image) también dentro de tmux.
Alacritty queda instalado y configurado como respaldo.

**Instalación:** paquete `.deb` nativo de
[mkasberg/ghostty-ubuntu](https://github.com/mkasberg/ghostty-ubuntu) en
`/usr/bin/ghostty` (lo hace `install.sh`, verificando el sha256). **No usar el
snap:** trae su propio Mesa, no ve el driver NVIDIA del sistema y dibuja por
software (`llvmpipe`, un hilo por núcleo), así que cada redibujado (mover el
cursor en Neovim, animaciones) dispara los 8 núcleos. Para comprobar que usa la
GPU: no debe haber hilos `llvmpipe-*` en `/proc/$(pgrep -x ghostty)/task/*/comm`
y `nvidia-smi` debe listar el proceso `ghostty`.

**Config espejo de Alacritty** (`ghostty/config`): mismos colores (Catppuccin
Mocha), fuente (JetBrainsMono Nerd Font 14, +1px de alto de línea), padding 0,
pantalla completa al iniciar, cursor de bloque fijo, `TERM=xterm-256color`.
Decisiones para que se comporte igual que Alacritty:

- `keybind = clear`: se borran todos los atajos propios de Ghostty (pestañas,
  splits, `alt+1..9`, `ctrl+enter`, `ctrl+shift+flechas`…) porque le quitaban
  teclas a tmux y Neovim. Solo quedan los equivalentes a los atajos por defecto
  de Alacritty (copiar/pegar, tamaño de fuente, scroll, buscar, nueva ventana)
  y los propios: `shift+enter` → `\x1b\r`, `F11` → pantalla completa.
- Ligaduras desactivadas (`-calt`, `-liga`, `-dlig`): Alacritty no las dibuja.
- Sin confirmación al cerrar, sin overlay de tamaño, sin notificaciones de
  copiado, y la integración con zsh no cambia el cursor.

**Ghostty residente (abre al instante):** arrancar Ghostty en frío tarda ~1 s
(GTK4 + OpenGL). Por eso corre como servicio de usuario:

- `app-com.mitchellh.ghostty.service` lo arranca con la sesión gráfica, sin
  ventana (`--initial-window=false`, una sola instancia).
- `quit-after-last-window-closed = false`: cerrar la última ventana no mata el
  proceso.
- El archivo D-Bus permite que, si no está corriendo, se levante solo al pedir
  una ventana.
- Atajo de GNOME `Ctrl+Alt+T` → `/usr/bin/ghostty +new-window` (lo configura
  `install.sh`, reutilizando la entrada que tuviera `Ctrl+Alt+T`).

Contras: ~100-150 MB de RAM siempre ocupados, y todas las ventanas viven en un
mismo proceso (si se cuelga, se cierran todas).

**Aplicar cambios de config:** como el proceso no se reinicia, después de
editar `ghostty/config`:

```bash
ghostty-reload   # alias de: systemctl --user reload app-com.mitchellh.ghostty
```

**Otros comandos útiles:**

```bash
systemctl --user status app-com.mitchellh.ghostty    # ¿está corriendo?
systemctl --user restart app-com.mitchellh.ghostty   # reiniciar (cierra ventanas)
ghostty +validate-config                             # validar la config
```

**Volver a Alacritty:** cambiar el comando del atajo a `alacritty` y
`systemctl --user disable --now app-com.mitchellh.ghostty`.

> Nota para una máquina nueva: Ubuntu trae por defecto su propio atajo
> `Ctrl+Alt+T` para la terminal (`gsettings get
> org.gnome.settings-daemon.plugins.media-keys terminal`). Si choca con el
> personalizado, cambiarlo o vaciarlo.

## Relacionado (otros repos)

- **tmux** (`~/.config/my-tmux-conf`): `allow-passthrough on` y
  `update-environment GHOSTTY_RESOURCES_DIR KITTY_WINDOW_ID`, necesarios para
  que las imágenes de Neovim pasen por tmux.
- **Neovim** (`~/.config/nvim`): lector de PDF en `lua/user/pdf.lua` y
  detección de Ghostty dentro de tmux en `lua/config/snacks/init.lua`.
