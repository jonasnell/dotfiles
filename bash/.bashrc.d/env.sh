# .bashrc.d/env.sh

# Auto-start tmux and close terminal on detach/exit
if command -v tmux &> /dev/null && [ -t 1 ] && [ -n "$PS1" ] && [[ ! "$TERM" =~ screen ]] && [[ ! "$TERM" =~ tmux ]] && [ -z "$TMUX" ] && [ "$TERM_PROGRAM" != "vscode" ]; then
    exec tmux new-session -A -s home -c "$HOME"
fi

# Set nvim as default text editor
export EDITOR=/usr/bin/nvim

# Improve history
HISTTIMEFORMAT="%F %T  "
HISTSIZE=-1
HISTFILESIZE=-1
export HISTCONTROL=ignoredups
shopt -s histappend cmdhist
PROMPT_COMMAND="history -a; ${PROMPT_COMMAND:-}"
trap 'history -a; trap - HUP; kill -HUP $$' HUP
trap 'history -a; trap - TERM; kill -TERM $$' TERM

# Store configs in .config
export SCIKIT_LEARN_DATA="$HOME/.cache/scikit_learn_data"
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"

# Ctrl+S to cycle forward in command history
stty -ixon

# source Cargo (Rust)
source "$HOME/.cargo/env"

# Starship prompt
if command -v starship &> /dev/null; then
    eval "$(starship init bash)"
fi

