
# ~/.zshrc
# Ctrl + Left / Right para mover por palabras
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

# Variantes que algunos terminals/tmux envían
bindkey '^[[5D' backward-word
bindkey '^[[5C' forward-word

# ---------- HISTORIAL ----------
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history

setopt appendhistory
setopt sharehistory
setopt hist_ignore_dups
setopt hist_ignore_space

# ---------- PATH ----------
[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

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

eval "$(starship init zsh)"
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
