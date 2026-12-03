alias ls='ls --color=auto'

alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
export GREP_COLORS='ms=01;38;5;203:mc=01;38;5;203:fn=38;5;75:ln=38;5;222:bn=38;5;222:se=38;5;73'
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias nv='nvim'
alias init='cd ~/.config/nvim/; nv init.lua'
alias imux='cd ~/.config/my-tmux-conf/; nv .tmux.conf'
alias bashe='cd ~; nv .bashrc'
alias shl='nv /home/august/dotfiles/'
alias nv2="NVIM_APPNAME=nvim-youtube nvim"
alias nv3="NVIM_APPNAME=nvim-sandbox nvim"
# Ghostty corre como servicio: aplicar cambios de ~/.config/ghostty/config
alias ghostty-reload='systemctl --user reload app-com.mitchellh.ghostty'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'
