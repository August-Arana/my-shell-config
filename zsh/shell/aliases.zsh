alias ls='ls --color=auto'
#alias dir='dir --color=auto'
#alias vdir='vdir --color=auto'

alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
export GREP_COLORS='ms=01;38;2;224;108;117:mc=01;38;2;224;108;117:fn=38;2;97;175;239:ln=38;2;229;192;123:bn=38;2;229;192;123:se=38;2;86;182;194'
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias nv='nvim'
alias di='cd ~/Dropbox/Ingenieria/2025'
alias dp='cd ~/Dropbox/02\ -\ Work/02\ -\ indicadores_premium_pack'
# /home/august/Dropbox/03 - Academics/01 - Software Engineering/2025/Second Semester
alias up='cd ~/up'
alias init='cd ~/.config/nvim/; nv init.lua'
alias imux='cd ~/.config/my-tmux-conf/; nv tmux.conf'
alias bashe='cd ~; nv .bashrc'
alias cup='ssh root@10.30.103.103'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'
