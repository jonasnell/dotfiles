# .bashrc.d/functions.sh

# Create and jump to directory
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Create a LaTeX project from ~/Templates/latex
texinit() {
    if [[ $# -lt 1 ]]; then
        printf 'Usage: texinit <dir> [template]\n' >&2
        return 1
    fi
    local tpl_root="$HOME/Templates/latex" dest="$1" tpl="${2:-}"
    if [[ -e "$dest" ]]; then
        printf 'Already exists: %s\n' "$dest" >&2
        return 1
    fi
    if [[ -z "$tpl" ]]; then
        local -a tpls=()
        local d
        for d in "$tpl_root"/*/; do
            [[ -d "$d" ]] && tpls+=("$(basename "$d")")
        done
        if [[ ${#tpls[@]} -eq 0 ]]; then
            printf 'No templates in ~/Templates/latex.\n' >&2
            return 1
        fi
        tpl="$(printf '%s\n' "${tpls[@]}" | fzf --reverse --prompt='template > ' --border=none)" || return 0
    fi
    if [[ ! -d "$tpl_root/$tpl" ]]; then
        printf 'Template not found: %s\n' "$tpl" >&2
        return 1
    fi
    cp -r "$tpl_root/$tpl" "$dest" || return $?
    cd "$dest" || return $?
}

# Extract archives and print the underlying command
extract() {
    if [[ $# -eq 0 ]]; then
        printf 'Usage: extract <archive>...\n' >&2
        return 1
    fi
    local f cmd=()
    for f in "$@"; do
        if [[ ! -f "$f" ]]; then
            printf 'Not a file: %s\n' "$f" >&2
            return 1
        fi
        case "$f" in
            *.tar|*.tar.*|*.tgz|*.tbz2|*.txz|*.tzst) cmd=(tar -xf "$f") ;;
            *.zip)  cmd=(unzip "$f") ;;
            *.7z|*.rar) cmd=(7z x "$f") ;;
            *.gz)   cmd=(gunzip -k "$f") ;;
            *.bz2)  cmd=(bunzip2 -k "$f") ;;
            *.xz)   cmd=(unxz -k "$f") ;;
            *.zst)  cmd=(zstd -d "$f") ;;
            *)      printf 'Unsupported archive: %s\n' "$f" >&2; return 1 ;;
        esac
        printf -- '-> %q' "${cmd[0]}"
        printf ' %q' "${cmd[@]:1}"
        printf '\n'
        "${cmd[@]}" || return $?
    done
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

    local taskbar_src="$HOME/.local/share/konveyor/source/widgets/taskbar/plasmoids/org.devl0rd.taskbar"
    local taskbar_dst="$HOME/.local/share/plasma/plasmoids/org.devl0rd.taskbar"
    if [[ -d "$taskbar_src" && -d "$taskbar_dst" ]] && ! diff -rq "$taskbar_src" "$taskbar_dst" >/dev/null 2>&1; then
        printf '────────────────────\n'
        kpackagetool6 -t Plasma/Applet -u "$taskbar_src"
    fi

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

