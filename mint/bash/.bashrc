# Enable the subsequent settings only in interactive sessions
case $- in
*i*) ;;
*) return ;;
esac

# Path to your oh-my-bash installation.
export OSH='/home/abhisava/.oh-my-bash'

# Set vi motion
set -o vi

# Set name of the theme to load. Optionally, if you set this to "random"
# it'll load a random theme each time that oh-my-bash is loaded.
# Empty: the prompt comes from powerline_ps1 at the bottom of this file
OSH_THEME=""

# If you set OSH_THEME to "random", you can ignore themes you don't like.
# OMB_THEME_RANDOM_IGNORED=("powerbash10k" "wanelo")
# You can also specify the list from which a theme is randomly selected:
# OMB_THEME_RANDOM_CANDIDATES=("font" "powerline-light" "minimal")

# Uncomment the following line to use case-sensitive completion.
# OMB_CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion. Case
# sensitive completion must be off. _ and - will be interchangeable.
# OMB_HYPHEN_SENSITIVE="false"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_OSH_DAYS=13

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you don't want the repository to be considered dirty
# if there are untracked files.
# SCM_GIT_DISABLE_UNTRACKED_DIRTY="true"

# Uncomment the following line if you want to completely ignore the presence
# of untracked files in the repository.
# SCM_GIT_IGNORE_UNTRACKED="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.  One of the following values can
# be used to specify the timestamp format.
# * 'mm/dd/yyyy'     # mm/dd/yyyy + time
# * 'dd.mm.yyyy'     # dd.mm.yyyy + time
# * 'yyyy-mm-dd'     # yyyy-mm-dd + time
# * '[mm/dd/yyyy]'   # [mm/dd/yyyy] + [time] with colors
# * '[dd.mm.yyyy]'   # [dd.mm.yyyy] + [time] with colors
# * '[yyyy-mm-dd]'   # [yyyy-mm-dd] + [time] with colors
# If not set, the default value is 'yyyy-mm-dd'.
# HIST_STAMPS='yyyy-mm-dd'

# Uncomment the following line if you do not want OMB to overwrite the existing
# aliases by the default OMB aliases defined in lib/*.sh
# OMB_DEFAULT_ALIASES="check"

# Would you like to use another custom folder than $OSH/custom?
# OSH_CUSTOM=/path/to/new-custom-folder

# To disable the uses of "sudo" by oh-my-bash, please set "false" to
# this variable.  The default behavior for the empty value is "true".
OMB_USE_SUDO=true

# To enable/disable display of Python virtualenv and condaenv
# OMB_PROMPT_SHOW_PYTHON_VENV=true  # enable
# OMB_PROMPT_SHOW_PYTHON_VENV=false # disable

# To enable/disable Spack environment information
# OMB_PROMPT_SHOW_SPACK_ENV=true  # enable
# OMB_PROMPT_SHOW_SPACK_ENV=false # disable

# Which completions would you like to load? (completions can be found in ~/.oh-my-bash/completions/*)
# Custom completions may be added to ~/.oh-my-bash/custom/completions/
# Example format: completions=(ssh git bundler gem pip pip3)
# Add wisely, as too many completions slow down shell startup.
completions=(
  git
  composer
  ssh
)

# Which aliases would you like to load? (aliases can be found in ~/.oh-my-bash/aliases/*)
# Custom aliases may be added to ~/.oh-my-bash/custom/aliases/
# Example format: aliases=(vagrant composer git-avh)
# Add wisely, as too many aliases slow down shell startup.
aliases=(
  general
)

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-bash/plugins/*)
# Custom plugins may be added to ~/.oh-my-bash/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
  git
  bashmarks
)

# Which plugins would you like to conditionally load? (plugins can be found in ~/.oh-my-bash/plugins/*)
# Custom plugins may be added to ~/.oh-my-bash/custom/plugins/
# Example format:
#  if [ "$DISPLAY" ] || [ "$SSH" ]; then
#      plugins+=(tmux-autoattach)
#  fi

# If you want to reduce the initialization cost of the "tput" command to
# initialize color escape sequences, you can uncomment the following setting.
# This disables the use of the "tput" command, and the escape sequences are
# initialized to be the ANSI version:
#
#OMB_TERM_USE_TPUT=no

source "$OSH"/oh-my-bash.sh

# User configuration
# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# ssh
# export SSH_KEY_PATH="~/.ssh/rsa_id"

# Set personal aliases, overriding those provided by oh-my-bash libs,
# plugins, and themes. Aliases can be placed here, though oh-my-bash
# users are encouraged to define aliases within the OSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias bashconfig="mate ~/.bashrc"
# alias ohmybash="mate ~/.oh-my-bash"

# yazi y
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# tmux t
function t() {
  if [ $# -eq 0 ]; then
    if [ -n "$TMUX" ]; then
      tmux choose-tree -s
    else
      tmux new-session -A -s main
    fi
  elif [ -n "$TMUX" ]; then
    tmux has-session -t "=$1" 2>/dev/null || tmux new-session -d -s "$1" -c "$PWD"
    tmux switch-client -t "=$1"
  else
    tmux new-session -A -s "$1" -c "$PWD"
  fi
}
_t_complete() {
  COMPREPLY=($(compgen -W "$(tmux list-sessions -F '#S' 2>/dev/null)" -- "${COMP_WORDS[COMP_CWORD]}"))
}
complete -F _t_complete t

# default ask model
export ASK_MODEL=gemma-4-26B

export EDITOR="nvim"
export VISUAL="nvim"

# ~/.local/bin (also used by the Antigravity CLI); skip if .profile already added it
case ":$PATH:" in
*":$HOME/.local/bin:"*) ;;
*) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# opencode
export PATH=/home/abhisava/.opencode/bin:$PATH
export PATH="/home/abhisava/.config/herd-lite/bin:$PATH"
export PHP_INI_SCAN_DIR="/home/abhisava/.config/herd-lite/bin:$PHP_INI_SCAN_DIR"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion

# Ollama tab-completion (models for `ollama run <TAB>`, etc.)
[ -f "$HOME/.bash_completion.d/ollama" ] && . "$HOME/.bash_completion.d/ollama"
. "$HOME/.cargo/env"

export TERMINAL="kitty"

# fzf + zoxide (fzf 0.74 has a built-in walker, no fd needed)
if command -v fzf >/dev/null 2>&1; then
  eval "$(fzf --bash)"
  export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
  # Move fzf file widget from Ctrl+T to Alt+T
  bind -m emacs-standard -x '"\et": fzf-file-widget'
  bind -m vi-command -x '"\et": fzf-file-widget'
  bind -m vi-insert -x '"\et": fzf-file-widget'
  bind -m emacs-standard -r '\C-t'
  bind -m vi-command -r '\C-t'
  bind -m vi-insert -r '\C-t'
  # Move fzf history widget from Ctrl+R to Alt+R
  bind -m emacs-standard -x '"\er": __fzf_history__'
  bind -m vi-command -x '"\er": __fzf_history__'
  bind -m vi-insert -x '"\er": __fzf_history__'
  bind -m emacs-standard -r '\C-r'
  bind -m vi-command -r '\C-r'
  bind -m vi-insert -r '\C-r'
fi
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init bash)"
fi

# Powerline prompt: filled user tag + chevron-separated path (Gruvbox)
# (overrides the oh-my-bash theme prompt; aliases/completions still load)
powerline_ps1() {
  local acc="250;189;47"    # #fabd2f accent  (orig 228)
  local ontag="60;56;54"    # #3c3836 tag text (orig 59)
  local brack="146;131;116" # #928374 bracket
  local lcap="" rcap="" sep=""
  local p="$PWD"
  case "$p" in
  "$HOME") p="~" ;;
  "$HOME"/*) p="~/${p#$HOME/}" ;;
  esac
  local -a parts=()
  if [[ "$p" == "~" ]]; then
    parts=("~")
  else
    local first=""
    if [[ "$p" == "~/"* ]]; then
      first="~"
      p="${p#\~/}"
    fi
    [[ -n "$first" ]] && parts+=("$first")
    local IFS='/' d
    read -ra dirs <<<"$p"
    for d in "${dirs[@]}"; do
      [[ -n "$d" ]] && parts+=("$d")
    done
  fi
  local line="\n\[\e[38;2;${brack}m\]┌─\[\e[0m\] "
  line+="\[\e[38;2;${acc}m\]${lcap}"
  line+="\[\e[48;2;${acc}m\e[38;2;${ontag}m\]"
  if [[ -n "${VIRTUAL_ENV:-}" ]]; then
    local raw="${VIRTUAL_ENV_PROMPT:-$(basename "$VIRTUAL_ENV")}"
    raw="${raw#"${raw%%[![:space:]]*}"}"
    raw="${raw%"${raw##*[![:space:]]}"}"
    if [[ "$raw" == "("*")" ]]; then
      raw="${raw#\(}"
      raw="${raw%\)}"
      raw="${raw#"${raw%%[![:space:]]*}"}"
      raw="${raw%"${raw##*[![:space:]]}"}"
    fi
    line+="(${raw}) "
  fi
  line+="\u"
  line+="\[\e[0m\e[38;2;${acc}m\]${rcap}\[\e[0m\] "
  local i n=${#parts[@]}
  for ((i = 0; i < n; i++)); do
    line+="\[\e[38;2;${acc}m\]${parts[i]}\[\e[0m\] "
    line+="\[\e[38;2;${acc}m\]${sep}\[\e[0m\] "
  done
  line+="\n\[\e[38;2;${acc}m\]\\\$\[\e[0m\] "
  PS1="$line"
}
# Prompt: starship, colored by pywal (see ~/.config/wal/templates/starship.toml).
# Must stay after zoxide/oh-my-bash: starship wraps the existing PROMPT_COMMAND
# hooks and keeps running them. To go back to the bash prompt above, replace
# this block with: _omb_util_add_prompt_command powerline_ps1
if command -v starship >/dev/null 2>&1; then
  export VIRTUAL_ENV_DISABLE_PROMPT=1 # starship shows the venv itself
  eval "$(starship init bash)"
else
  _omb_util_add_prompt_command powerline_ps1
fi

# Run fastfetch on shell initialization (skipped in VSCode and Neovim terminals,
# including external terminals opened from VSCode, which inherit CHROME_DESKTOP)
if [ "$TERM_PROGRAM" != "vscode" ] && [ "$CHROME_DESKTOP" != "com.microsoft.VSCode.desktop" ] &&
  [ -z "$NVIM" ] && [ -z "$NVIM_LISTEN_ADDRESS" ]; then
  fastfetch
fi

# Aliases
alias lg="lazygit"

# # Android SDK environment for React Native
# [ -f "$HOME/.android-sdk-env" ] && . "$HOME/.android-sdk-env"
. "/home/abhisava/.deno/env"
