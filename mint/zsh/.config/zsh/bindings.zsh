# =========================================================
# Keybindings
# =========================================================

# Cursor shape per vi mode
ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BEAM
ZVM_NORMAL_MODE_CURSOR=$ZVM_CURSOR_BLOCK
ZVM_VISUAL_MODE_CURSOR=$ZVM_CURSOR_BLOCK

# Disable command mode line highlight
ZVM_VI_HIGHLIGHT_BACKGROUND=none
ZVM_VI_HIGHLIGHT_FOREGROUND=none
ZVM_VI_HIGHLIGHT_EXTRASTYLE=none

# zsh-vi-mode resets all bindings on init, so custom bindings
# must be registered via this hook to survive.
zvm_after_init() {
  # Ctrl+Right -> move forward one word (^[[1;5C is the terminal escape code)
  bindkey '^[[1;5C' forward-word

  # Ctrl+Left -> move backward one word (^[[1;5D is the terminal escape code)
  bindkey '^[[1;5D' backward-word

  # Ctrl+F -> fzf file picker (no hidden files)
  bindkey '^F' _fzf_file_no_hidden

  # Ctrl+\ -> toggle autosuggestions (useful for screen recordings)
  bindkey '^\' autosuggest-toggle

  # Up/Down -> history beginning search (bash-like: prefix match when typed,
  # plain history scroll when the line is empty)
  for m in emacs viins vicmd; do
    bindkey -M $m '^[[A' history-beginning-search-backward
    bindkey -M $m '^[[B' history-beginning-search-forward
    # Shift+Enter (kitty sends ^[[13;2u, see kitty.conf) -> same as Enter
    bindkey -M $m '^[[13;2u' accept-line
  done

  # Only overwrite Ctrl+R if fzf is installed and its widgets are loaded
  if zle -l | grep -q fzf-history-widget; then
    # Bind fzf specifically to the vi-insert mode (-M viins)
    bindkey -M viins '^R' fzf-history-widget
  fi
}
