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
export HISTCONTROL=ignoreboth
shopt -s histappend
PROMPT_COMMAND="history -a; history -n; ${PROMPT_COMMAND:-}"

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

