#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"
cd "$DOTFILES_DIR"

ALL_PACKAGES=(
    bash
    fastfetch
    kitty
    konveyor
    nvim
    obsidian
    restic
    scripts
    starship
    tmux
    vicinae
    vim
    wezterm
)

STOW_PACKAGES=()
INSTALL_KEYD=false

if [[ $# -gt 0 ]]; then
    for arg in "$@"; do
        pkg="${arg%/}"
        if [[ "$pkg" == "--all" ]]; then
            STOW_PACKAGES=("${ALL_PACKAGES[@]}")
            INSTALL_KEYD=true
        elif [[ "$pkg" == "keyd" ]]; then
            INSTALL_KEYD=true
        elif [[ " ${ALL_PACKAGES[*]} " == *" $pkg "* ]]; then
            STOW_PACKAGES+=("$pkg")
        else
            echo "❌ Unknown package: '$pkg'" >&2
            echo "Available packages: ${ALL_PACKAGES[*]} keyd (or --all)" >&2
            exit 1
        fi
    done
else
    STOW_PACKAGES=("${ALL_PACKAGES[@]}")
fi

if [[ ${#STOW_PACKAGES[@]} -gt 0 ]]; then
    # Pre-create parent directories so Stow doesn't symlink whole folders
    mkdir -p "$HOME/.config" "$HOME/.config/konveyor" "$HOME/.config/restic" "$HOME/.config/systemd/user" "$HOME/.local/bin" "$HOME/.local/share" "$HOME/.local/share/vicinae" "$HOME/Vault/.obsidian/plugins"

    echo "Installing dotfiles (${STOW_PACKAGES[*]})..."
    for pkg in "${STOW_PACKAGES[@]}"; do
        while IFS= read -r -d '' item; do
            rel="${item#$pkg/}"
            target="$HOME/$rel"
            if [[ -e "$target" && ! -L "$target" ]]; then
                echo "  -> Backing up $rel"
                mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
                mv "$target" "$BACKUP_DIR/$rel"
            fi
        done < <(find "$pkg" -mindepth 1 -maxdepth 4 \
            ! -path "$pkg/.config" \
            ! -path "$pkg/.config/konveyor" \
            ! -path "$pkg/.config/restic" \
            ! -path "$pkg/.config/systemd" \
            ! -path "$pkg/.config/systemd/user" \
            ! -path "$pkg/.local" \
            ! -path "$pkg/.local/bin" \
            ! -path "$pkg/.local/share" \
            ! -path "$pkg/.local/share/vicinae" \
            ! -path "$pkg/Vault" \
            ! -path "$pkg/Vault/.obsidian" \
            ! -path "$pkg/Vault/.obsidian/plugins" \
            -prune -print0)

        echo "  -> Stowing $pkg"
        stow -R -d "$DOTFILES_DIR" -t "$HOME" "$pkg"
    done
fi

if [[ "$INSTALL_KEYD" == true ]]; then
    echo "Installing keyd..."
    keyd check keyd/etc/keyd/default.conf
    sudo install -Dm644 keyd/etc/keyd/default.conf /etc/keyd/default.conf
    sudo install -Dm644 keyd/etc/libinput/local-overrides.quirks /etc/libinput/local-overrides.quirks
    sudo keyd reload
fi

echo "✅ Dotfiles installed!"
