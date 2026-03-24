
# ~/.zshrc

# ---------- HISTORIAL ----------
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history

setopt appendhistory
setopt sharehistory
setopt hist_ignore_dups
setopt hist_ignore_space

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# ---------- COMPLETION ----------
autoload -Uz compinit
compinit

# ---------- ALIASES ----------
[ -f ~/.config/shell/aliases.zsh ] && source ~/.config/shell/aliases.zsh

# ---------- PLUGINS ----------
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# ---------- PROMPT (temporal simple) ----------
PROMPT='%n@%m:%~ %# '
. "$HOME/.local/bin/env"

eval "$(starship init zsh)"
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
