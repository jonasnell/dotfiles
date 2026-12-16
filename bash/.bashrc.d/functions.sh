# .bashrc.d/functions.sh

# Create and jump to directory
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Symlink a directory into ~/Projects for tmux-sessionizer
pin() {
    local target="${2:-$PWD}"
    target="$(realpath "$target")" || return 1
    [[ -d "$target" ]] || { printf 'Not a directory: %s\n' "$target" >&2; return 1; }
    local name="${1:-$(basename "$target")}"
    local link="$HOME/Projects/$name"
    if [[ -e "$link" || -L "$link" ]]; then
        printf 'Already exists: %s\n' "$link" >&2
        return 1
    fi
    ln -s "$target" "$link"
    printf 'Pinned: ~/Projects/%s -> %s\n' "$name" "${target/#$HOME/\~}"
}

unpin() {
    local link
    if [[ $# -ge 1 ]]; then
        link="$HOME/Projects/$1"
    else
        local -a links=()
        local d
        for d in "$HOME/Projects"/*; do
            [[ -L "$d" ]] && links+=("$(basename "$d")")
        done
        if [[ ${#links[@]} -eq 0 ]]; then
            printf 'No pinned projects in ~/Projects.\n'
            return 0
        fi
        local picked
        picked="$(printf '%s\n' "${links[@]}" | fzf --reverse --prompt='unpin > ' --border=none)" || return 0
        link="$HOME/Projects/$picked"
    fi
    if [[ ! -L "$link" ]]; then
        printf 'Not a symlink: %s\n' "$link" >&2
        return 1
    fi
    rm "$link"
    printf 'Unpinned: ~/Projects/%s\n' "$(basename "$link")"
}

# Update-all (system + flatpak)
update() {
    sudo dnf upgrade --refresh "$@" || return $?

    printf '────────────────────\n'

    flatpak update -y || return $?

    printf '────────────────────\n'

    if ! sudo dnf needs-restarting; then
        printf '\n'
        read -r -p 'Reboot now? [Y/n] ' answer
        case "$answer" in
            ""|[yY]|[yY][eE][sS]) systemctl reboot ;;
        esac
    fi
}

# Readline Vi-mode clipboard integration
_rl_copy() {
    printf "%s" "$READLINE_LINE" | wl-copy
}

_rl_paste() {
    local clip pos=$(( READLINE_POINT + $1 ))
    clip=$(wl-paste -n 2>/dev/null) || return
    (( pos > ${#READLINE_LINE} )) && pos=${#READLINE_LINE}
    READLINE_LINE="${READLINE_LINE:0:$pos}${clip}${READLINE_LINE:$pos}"
    READLINE_POINT=$(( pos + ${#clip} - 1 ))
}

bind -m vi-command -x '" y": _rl_copy'
bind -m vi-command -x '" p": _rl_paste 1'
bind -m vi-command -x '" P": _rl_paste 0'

