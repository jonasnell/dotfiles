# Dotfiles

Personal configuration files managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Included Configs

- **bash** – Shell config, aliases, functions, and readline settings
- **fastfetch** - Fastfetch system info config
- **keyd** – System-wide key remapping and libinput quirk (installed via `./install.sh keyd`)
- **kitty** - Kitty terminal config
- konveyor - Konveyor KDE Plasma scrolling window manager (KWin effect)
- **nvim** – Neovim setup
- **obsidian** - Obsidian settings, plugins and snippets
- **packages** - Lists of manually installed DNF packages, extra repos, Flatpak apps, and pipx packages (updated via `pkg-dump`)
- **restic** - Daily encrypted backup configuration and systemd user timer (Google Drive via `rclone`)
- **scripts** - Helper scripts (`pkg-dump`, `plasma-layout`, `restic-backup`, `tmux-sessionizer`, `vault-sync`)
- **starship** – Starship prompt config
- **tmux** – Terminal multiplexer config
- **vicinae** – Launcher settings, scripts and themes
- **vim** – Vim config
- **wezterm** – WezTerm terminal config

## Installation

1. Install `git` and `stow`.
2. Clone this repository and run the install script:

```bash
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
./install.sh

```

The script automatically backs up any conflicting files or config directories to `~/.dotfiles_backup/` before symlinking everything into `$HOME`.

### keyd

Because `keyd` and its `libinput` quirk live under `/etc/` (requiring `sudo`), install them explicitly:

```bash
cd ~/dotfiles
./install.sh keyd    # Install keyd + libinput configs and reload keyd
./install.sh --all   # Install all $HOME configs plus keyd
```

