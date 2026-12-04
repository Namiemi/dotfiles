# Better ls
alias ls='eza --icons auto'

# Detailed listing
alias l='eza -lh --icons --git'

# Detailed listing including hidden files
alias ll='eza -lah --icons auto --git'

# Tree view
alias tree='eza --tree --icons auto'

# Reuse ls completions for eza (avoids defining a separate completion function)
compdef eza=ls

# Better cat
alias cat='bat'

# =========================================================
# Core utilities
# =========================================================

alias grep='rg --color=auto'
alias diff='diff --color=auto'
alias df='df -h'

# =========================================================
# Navigation
# =========================================================

alias -- -='cd -'  # -- prevents - being parsed as a flag; cd - jumps to previous directory

lf() { # zsh follow lf navigation
    tmp=$(mktemp)
    command lf -last-dir-path="$tmp" "$@"
    if [ -f "$tmp" ]; then
        dir=$(cat "$tmp")
        rm -f "$tmp"
        [ -d "$dir" ] && [ "$dir" != "$(pwd)" ] && cd "$dir"
    fi
}


# =========================================================
# Yazi
# =========================================================

function sy() {
  local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  command sudo yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
  command rm -f -- "$tmp"
}

function y() {
  local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
  command rm -f -- "$tmp"
}

# =========================================================
# Editor
# =========================================================

alias vim='nvim'
alias v='nvim'

# =========================================================
# Git
# =========================================================

alias glog='PAGER="less -F -X" git log'                              # -F quit if one screen, -X no clear on exit
alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
alias gadog='PAGER="less -F -X" git log --all --decorate --oneline --graph'

# =========================================================
# Video
# =========================================================

alias stream='mpv av://v4l2:/dev/video4 --fullscreen --demuxer-lavf-o=input_format=mjpeg,framerate=30 --profile=low-latency --untimed'

# =========================================================
# Tmux
# =========================================================

alias t='tmux new-session -A -s "$(basename "$PWD" | tr -d .)"'
alias tl="tmux list-sessions -F '#{s/ [a-f0-9][a-f0-9][a-f0-9][a-f0-9]$//:session_name}' 2>/dev/null || echo 'no sessions'"
alias ta='tmux attach-session'
alias to='tmux attach-session -t'

# =========================================================
# Herdr
# =========================================================

alias h='herdr --session "$(basename "$PWD" | tr -d .)"'
alias hl='herdr session list'
alias ha='herdr'
alias ho='herdr session attach'

# =========================================================
# Git
# =========================================================

alias lg='lazygit'

# =========================================================
# Enterprise Architect
# =========================================================

ea() {
  local prefix="$HOME/.wine-ea64"
  local exe='C:\Program Files\Sparx Systems\EA\EA.exe'

  if [[ -z "$1" ]]; then
    WINEPREFIX="$prefix" wine "$exe" >/dev/null 2>&1 &!
    return
  fi

  if [[ ! -f "$1" ]]; then
    echo "ea: file '$1' tidak ditemukan" >&2
    return 1
  fi

  local winpath
  winpath=$(WINEPREFIX="$prefix" winepath -w "$(realpath "$1")" 2>/dev/null)
  WINEPREFIX="$prefix" wine "$exe" "$winpath" >/dev/null 2>&1 &!
}


# =========================================================
# Antigravity
# =========================================================

alias agy='agy --mode auto'


# =========================================================
# Miscellaneous
# =========================================================

alias bizagi='WINEPREFIX="$HOME/.wine-bizagi29" wine "$HOME/.wine-bizagi29/drive_c/Program Files/Bizagi/Bizagi Process Modeler/Modeler/BizagiProcessModeler.exe"'


