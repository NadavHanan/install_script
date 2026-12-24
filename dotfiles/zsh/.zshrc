mkdir -p ~/.local/state ~/.cache/zsh   # for the history and completion cache below
HISTFILE="$HOME/.local/state/zsh-history"
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY

export EDITOR='nvim'
export VISUAL='nvim'
export MANPAGER='nvim +Man!'

# vi mode
bindkey -v
# Change cursor shape for different vi modes.
function zle-keymap-select {
  if [[ ${KEYMAP} == vicmd ]] ||
     [[ $1 = 'block' ]]; then
    echo -ne '\e[1 q'

  elif [[ ${KEYMAP} == main ]] ||
       [[ ${KEYMAP} == viins ]] ||
       [[ ${KEYMAP} = '' ]] ||
       [[ $1 = 'beam' ]]; then
    echo -ne '\e[5 q'
  fi
}
zle -N zle-keymap-select
# Use beam shape cursor on startup.
echo -ne '\e[5 q'
# Use beam shape cursor for each new prompt.
preexec() {
   echo -ne '\e[5 q'
}

# aliases
alias ls='eza'
alias ll='eza -lh --icons --total-size'
alias v='nvim'
alias o='xdg-open'
alias p='sudo pacman'
alias prt='bat -l conf -p'
alias tlf='tldr -l| fzf --preview="tldr --color=always {1}" --preview-window="80%" --padding 5,30 --style=minimal'
alias pfzf='pacman -Qeq| fzf --preview="pacman -Qi {1}" --preview-window="80%" --style=minimal'
alias afzf='fzf "preview=bat --style=numbers --color=always --line-range :500 {}"'
alias dlm='yt-dlp --extract-audio --audio-format mp3 --audio-quality 0 -P "~/Music"'

t () {
  if tmux has-session 2>/dev/null; then
    tmux attach
  else
    tmux new -d -s main 'nvim'
    tmux new-window -t main:2
    tmux attach-session -t main
  fi
}
mem() { echo "$(date -u +'%F %T') $*" >> ~/Documents/md_files/mem.md }
# find imports in python files
pyimprts() { find . -name '*.py' -type f -not -path '*/.*' -exec grep import {} ';' | sort -u }

fpath=(~/.local/share/zsh/site-functions $fpath)
autoload -Uz compinit && compinit -d ~/.cache/zsh/zcompdump

# cmp opts
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS} ma=0\;33
zstyle ':completion:*' squeeze-slashes false
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

setopt correct
PROMPT="%F{blue} %~ %f"

source <(fzf --zsh)

source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# PATH (~/.local/bin is added for the whole session in ~/.config/uwsm/env)
export PATH="$HOME/.local/bin:$HOME/.pi/agent/bin:$PATH"

# API keys and other secrets: kept out of the repo
[[ -f $ZDOTDIR/secrets.zsh ]] && source $ZDOTDIR/secrets.zsh
