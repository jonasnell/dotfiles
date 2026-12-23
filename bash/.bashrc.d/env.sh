# .bashrc.d/env.sh

# Auto-start tmux and close terminal on detach/exit
if command -v tmux &> /dev/null && [ -t 1 ] && [ -n "$PS1" ] && [[ ! "$TERM" =~ screen ]] && [[ ! "$TERM" =~ tmux ]] && [ -z "$TMUX" ] && [ "$TERM_PROGRAM" != "vscode" ]; then
    n=0
    while tmux has-session -t "=$n" 2>/dev/null; do ((++n)); done
    exec tmux new-session -s "$n" -c "$HOME"
fi

# Set nvim as default editor and man pager
export EDITOR=/usr/bin/nvim
export VISUAL="$EDITOR"
export MANPAGER='nvim +Man!'

# Improve history
HISTTIMEFORMAT="%F %T  "
HISTSIZE=-1
HISTFILESIZE=-1
export HISTCONTROL=ignoredups:erasedups
shopt -s histappend cmdhist cdspell globstar
PROMPT_COMMAND="history -a; ${PROMPT_COMMAND:-}"
trap 'history -a; trap - HUP; kill -HUP $$' HUP
trap 'history -a; trap - TERM; kill -TERM $$' TERM

# Store configs in .config
export SCIKIT_LEARN_DATA="$HOME/.cache/scikit_learn_data"
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"

# Ctrl+S to cycle forward in command history
stty -ixon

# source Cargo (Rust)
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Starship prompt
if command -v starship &> /dev/null; then
    eval "$(starship init bash)"
fi

# fzf
if command -v fzf &> /dev/null; then
    if command -v fd &> /dev/null; then
        export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
    fi
    export FZF_DEFAULT_OPTS="--tmux center,75%,60% --reverse --border=rounded --bind 'start:execute-silent(printf \"\033[5 q\" > /dev/tty)' --color='bg+:#363537,fg:#f7f1ff,fg+:#f7f1ff,hl:#fce566,hl+:#fce566,pointer:#7bd88f,marker:#fd9353,prompt:#5ad4e6,spinner:#948ae3,info:#69676c,border:#7bd88f'"
    if command -v bat &> /dev/null; then
        export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
    fi
    export FZF_ALT_C_OPTS="--preview 'ls -Ah --color=always {}'"
    eval "$(fzf --bash)"
    bind -m vi-command '"\C-f": "\C-z\ec\C-z"'
    bind -m vi-insert '"\C-f": "\C-z\ec\C-z"'
fi

# Minimal system summary on new terminal or tmux window/session
if [ -t 1 ] && [ -n "${PS1:-}" ] && [ -z "${NVIM:-}" ] && [ -z "${TMUX_RESTORING:-}" ] && [ "${TERM_PROGRAM:-}" != "vscode" ] \
    && command -v fastfetch &> /dev/null && [ -f "$HOME/.config/fastfetch/minimal.jsonc" ]; then
    if [ -n "${TMUX:-}" ]; then
        if [ "$(tmux display-message -t "$TMUX_PANE" -p '#{window_panes}:#{pane_pid}' 2>/dev/null)" = "1:$$" ]; then
            fastfetch -c "$HOME/.config/fastfetch/minimal.jsonc"
        fi
    elif [ "${SHLVL:-0}" -eq 1 ]; then
        fastfetch -c "$HOME/.config/fastfetch/minimal.jsonc"
    fi
fi
unset TMUX_RESTORING

