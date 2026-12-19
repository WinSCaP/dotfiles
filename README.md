<p align="center">
  <img src="docs/images/banner.png" alt="dotfiles - Chezmoi, Dracula, Linux, Server, Windows" width="100%" />
</p>

Cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/), styled around the [Dracula](https://draculatheme.com/) palette and `FiraCode Nerd Font Mono`. One repository provisions Linux workstations, headless Debian/Ubuntu servers, and Windows machines with PowerShell, Windows Terminal, VS Code, and Notepad++.

## Table of Contents

- [Quick Start](#quick-start)
- [Automatic OS & Profile Routing](#automatic-os--profile-routing)
- [Teaching Nudges & Interactive Cheat Sheet](#teaching-nudges--interactive-cheat-sheet)
- [Terminal Stack (Zsh, Starship, tmux, fzf, Neovim)](#terminal-stack-zsh-starship-tmux-fzf-neovim)
- [Linux Bootstrap & KDE Plasma 6 Automation](#linux-bootstrap--kde-plasma-6-automation)
- [Windows & PowerShell Function Library](#windows--powershell-function-library)
- [Customization & Local Overrides](#customization--local-overrides)
- [Repository Layout](#repository-layout)

---

## Quick Start

### Linux (Desktop or Server)

Install chezmoi and apply the repository in one step:

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin" init --apply WinSCaP
```

If you already have chezmoi installed:

```bash
chezmoi init --apply WinSCaP
```

During `chezmoi init`, `.chezmoi.toml.tmpl` detects your OS, Linux distribution, and WSL status, then prompts for optional feature switches (`terminal`, `multimedia`, `desktop_apps`, `opensuse_extras`, `virtualization`) on Linux desktops and optional toolchains (`rust`, `devops`, `powershell`) on non-server hosts. Ubuntu and Debian hosts default to `server = true` and skip prompts and desktop packages; WSL hosts automatically skip GUI, KDE, and codec packages.

### Updating an Existing Machine

Pull the latest fixes from GitHub, refresh `.chezmoi.toml` for any new switches, apply changes, and reload Zsh:

```bash
chezmoi update --init && exec zsh
```

To pull and apply config fixes only (e.g. `nudges.zsh` or shell/editor configs) without running package scripts:

```bash
chezmoi update --init --exclude=scripts && exec zsh
```

### Windows (PowerShell)

```powershell
winget install twpayne.chezmoi
chezmoi init --apply WinSCaP
```

Bootstrap scripts self-elevate to install packages with Winget and Chocolatey, install VS Code extensions, and copy configs into Windows application directories.

---

## Automatic OS & Profile Routing

<p align="center">
  <img src="docs/images/profiles-architecture.png" alt="Automatic OS and Profile Routing across Linux Desktop, Headless Server, and Windows" width="100%" />
</p>

Three root files control what lands on each machine:

- **`.chezmoi.toml.tmpl`** detects `chezmoi.os`, `osRelease.id`, and WSL kernels (`microsoft` in kernel release). Ubuntu and Debian hosts automatically get `server = true`, and desktop features (`terminal`, `multimedia`, `desktop_apps`, `opensuse_extras`, `virtualization`) and toolchains (`rust`, `devops`, `powershell`) are configured as opt-in switches.
- **`.chezmoiignore`** excludes Windows configs and `.bat`/`.ps1` scripts on Linux, excludes Unix shells and configs on Windows, skips KDE/Konsole/Ghostty files on servers and WSL, and strips LazyVim plugin files when `server = true`.
- **`.chezmoiexternal.toml`** fetches Dracula skins for Midnight Commander, the Dracula colorscheme for Konsole (Linux desktops only), and the latest `argocd` CLI binary into `~/.local/bin/argocd` when `toolchains.devops = true`.

---

## Teaching Nudges & Interactive Cheat Sheet

<p align="center">
  <img src="docs/images/nudges-and-cheats.png" alt="Teaching Nudges and Interactive fzf Cheat Sheet in Zsh" width="100%" />
</p>

`dot_config/zsh/nudges.zsh` helps you build muscle memory for modern CLI tools without breaking legacy commands. When you type a traditional tool in an interactive terminal, the wrapper prints a short Dracula-colored hint to `stderr` and then runs the real command as expected.

### Wrapped Commands

| Legacy command | Suggested tool | Trigger condition |
| --- | --- | --- |
| `cat` | `bat` | Always (when `bat` is installed) |
| `grep` | `rg` (ripgrep) | Always (passes `--color=auto` to `grep`) |
| `find` | `fd` | Always |
| `ls` | `eza` | Always (passes `--color=auto` to `ls`) |
| `vim`, `vi`, `nano` | `nvim` | Always (falls back to `nvim` if the legacy editor is missing) |
| `cd <dir>` | `zoxide` (`z` / `zi`) | Directory arguments only (skips bare `cd`, `cd -`, `cd .`, `cd ..`, `cd ~`) |
| `git clone <url>` | `gh` | Only when cloning a `github.com` URL |

### Controls & Safety

- **Toggle in any session:** run `nudges off`, `nudges on`, or `nudges` (status check).
- **Script-safe:** `_nudge` checks that the shell is interactive and `stdin`, `stdout`, and `stderr` are all TTYs (`[[ -o interactive && -t 0 && -t 1 && -t 2 ]]`). Piped commands and scripts produce no hint output.
- **Extra aliases:** `dirs` (`dirs -v`), `ip` (`ip -color=auto`), and `k` (`kubectl`, if installed).

### Interactive Cheat Sheet (`cheats` / `learn`)

Run `cheats` or `learn` (optionally with a filter like `cheats tmux` or `learn rg`) to search 50+ curated commands covering `gh`, `nvim`, `tmux`, `fzf`, `zoxide`, `bat`, `rg`, `fd`, `eza`, and `lazygit`:

- Opens an interactive `fzf` picker when running in a TTY with `fzf` available.
- Falls back to `grep` when given a query without `fzf`, or `bat --plain --language=tsv` otherwise.

---

## Terminal Stack (Zsh, Starship, tmux, fzf, Neovim)

<p align="center">
  <img src="docs/images/terminal-stack.png" alt="Unified Dracula Terminal Stack showing tmux, Starship, fzf, bat, and eza" width="100%" />
</p>

### Zsh (`dot_zshenv`, `dot_zprofile.tmpl`, `dot_zshrc.tmpl`)

- **XDG-clean layout:** `dot_zshenv` points `ZDOTDIR` to `~/.config/zsh`. History (100,000 entries, shared and deduplicated), completion dumps, GnuPG, Cargo, Rustup, SQLite, Less, and `.NET` state all live inside XDG directories.
- **Desktop plugins via Zinit:** On desktop hosts (`server = false`), Zinit auto-bootstraps `zsh-completions`, `fzf-tab`, `zsh-autosuggestions`, `zsh-syntax-highlighting` (Dracula palette), and `OMZP::sudo`. Server hosts skip Zinit for instant startup.
- **Fuzzy search & previews (`fzf` + `fd` + `bat` + `eza`):**
  - `Ctrl-R`: fuzzy search shell history.
  - `Ctrl-T`: find files via `fd` with syntax-highlighted `bat` previews.
  - `Alt-C`: jump to subdirectories via `fd` with `eza --tree` previews.
  - `Tab` (`fzf-tab`, desktop): live directory previews for `cd`/`z` and file previews for `bat`/`nvim`/`cat`/`less`.
- **Navigation & man pages:** `zoxide` initializes `z` and `zi` directly. `MANPAGER` renders man pages through `bat` with syntax highlighting.
- **Local toolchains preserved:** Sources `~/.local/bin/env`, Conda (`~/miniconda3`), and `~/.config/zsh/local.zsh` if present.

### Starship (`dot_config/starship.toml.tmpl`)

Shows the OS icon, user and host (or WSL distro name when `wsl = true`), SSH globe icon on remote hosts, truncated path, Git branch/status/line diff metrics, command duration, background jobs, a right-aligned 24-hour clock, and a green/red `λ` prompt symbol.

### tmux (`dot_config/tmux/tmux.conf`)

A zero-plugin Dracula setup shared across desktops and servers:

| Shortcut | Action |
| --- | --- |
| `Ctrl-b \|` / `Ctrl-b -` | Split vertically / horizontally in current directory |
| `Ctrl-b h/j/k/l` | Move between panes (vim keys) |
| `Ctrl-b H/J/K/L` | Resize active pane (repeatable) |
| `Shift+Left` / `Shift+Right` | Switch windows without prefix |
| `Ctrl-b [` (`v` select, `y` copy) | Vi copy mode with OSC 52 clipboard (works over SSH) |
| `Ctrl-b r` | Reload `~/.config/tmux/tmux.conf` |

The top status bar displays the session badge in purple (turning orange `PREFIX` while `Ctrl-b` is active), active windows in green, and hostname plus 24-hour time on the right.

### Neovim (`dot_config/nvim/`)

- **Desktop (`server = false`):** Bootstraps `lazy.nvim` and [LazyVim](https://www.lazyvim.org/) with `Mofiqul/dracula.nvim`, relative line numbers, `scrolloff = 8`, `confirm = true`, and centered scrolling/search keymaps (`<C-d>`, `<C-u>`, `n`, `N`). Press `<Space>` to browse keymaps with `which-key` or run `:LazyExtras` to add language packs.
- **Server (`server = true`):** Loads a standalone zero-plugin `init.lua` using the built-in `habamax` colorscheme, persistent undo, system clipboard, trailing whitespace indicators, split navigation (`<C-h/j/k/l>`), `<leader>e` netrw explorer, yank highlight, and cursor-position restore.

### Terminals, Git & Viewers

- **Ghostty (`dot_config/ghostty/config`):** Dracula theme, `FiraCode Nerd Font Mono`, `xterm-256color` terminfo for clean SSH sessions, Zsh integration, 50k scrollback, and OSC 52 clipboard writes.
- **Konsole (`dot_config/konsolerc`, `dot_local/share/konsole/`):** Dracula profile launching Zsh with Fira Code.
- **LazyGit (`dot_config/lazygit/config.yml`):** Full Dracula border/selection/diff palette with Nerd Fonts v3 icons and GPG override enabled.
- **bat & Midnight Commander:** Configured with the Dracula theme (`dot_config/bat/config`, `dot_config/private_mc/ini`).

---

## Linux Bootstrap & KDE Plasma 6 Automation

### Distro Bootstrap (`run_onchange_before_install-requirements.sh.tmpl`)

Installs the core CLI stack (`zsh`, `git`, `neovim`, `tmux`, `fzf`, `bat`, `ripgrep`, `curl`, `jq`, `unzip`, `mc`, `starship`) across Fedora, Ubuntu/Debian, openSUSE, and Arch, then applies any enabled switches (and automatically re-runs when you toggle switches in `~/.config/chezmoi/chezmoi.toml`):

- **Core per distro:** Installs `gh`, `fd`, `zoxide`, `eza`, `lazygit`, `gnupg`, and `shellcheck` (with COPR/GitHub apt repo fallbacks and `batcat`/`fdfind` symlinks on Ubuntu/Debian), and sets `zsh` as your login shell.
- **`features.terminal`:** Installs Ghostty and `FiraCode Nerd Font` (Linux desktops only).
- **`features.multimedia`:** Installs RPM Fusion + `ffmpeg` + gstreamer codecs + VLC on Fedora, `opi codecs` + VLC on openSUSE, or `vlc`/`ffmpeg` on Ubuntu/Debian/Arch.
- **`features.desktop_apps`:** Installs `thunderbird`, `nextcloud-client`/`nextcloud-desktop`, `freerdp`, `p7zip`/`unrar`, and configures Flathub.
- **`features.opensuse_extras`:** Installs Microsoft Edge and VS Code via `opi` (openSUSE desktops only).
- **`features.virtualization`:** Installs KVM, `libvirt`, and `virt-manager`, enables `libvirtd`, and adds your user to the `libvirt`/`kvm` groups.
- **`toolchains.rust` / `toolchains.devops` / `toolchains.powershell`:** Installs `rustup`/`cargo` (in XDG paths), downloads `argocd` via `.chezmoiexternal.toml`, or installs `pwsh`.

### KDE Plasma 6 & 24-Hour Locale (`run_onchange_after_configure-kde.sh.tmpl`)

On Linux desktops with KDE Plasma 6 (`kwriteconfig6`), chezmoi applies:

- Automatic Light/Dark Breeze look-and-feel switching and `FiraCode Nerd Font Mono` fixed-width font.
- Firefox as default browser (using a `~/.local/bin/qtpaths -> /usr/bin/qtpaths6` shim on Plasma 6 when Qt 5 `qtpaths` is absent), 15-minute lockscreen timeout, and NumLock enabled at startup.
- 24-hour clock enforced across every Plasma digital clock applet (`use24hFormat=2`).
- **English UI + 24-hour time everywhere:** `dot_config/environment.d/locale.conf`, `dot_config/plasma-localerc`, and `dot_zprofile.tmpl` set `LANG=en_US.UTF-8` with `LC_TIME=nl_NL.UTF-8` (or `C.UTF-8` on servers) and explicitly unset `LC_ALL` so 24-hour formatting is never overridden. Also syncs `/etc/locale.conf` whenever `plasma-localerc` changes.

---

## Windows & PowerShell Function Library

<p align="center">
  <img src="docs/images/windows-powershell.png" alt="Windows Sync Pipeline and PowerShell Alias and Function Library" width="100%" />
</p>

### Package Bootstrap & Safe Config Sync

- **`run_once_before_install-requirements.ps1.tmpl` & `run_after_install-packages-windows.ps1.tmpl`** install and upgrade Winget apps (PowerShell, Windows Terminal, Git, Starship, VS Code, PowerToys, Firefox, PuTTY, VLC, Notepad++, Remote Desktop Manager, Mattermost), Chocolatey packages (`ripgrep`, `neovim`, `firacode`, `nerd-fonts-FiraCode`, `openssh`), and VS Code extensions (Dracula, Remote WSL, PowerShell, Error Lens, Helm IntelliSense, Firefox Debug).
- **`dot_config/powershell/setup.ps1`** provides an optional interactive Scoop installer and enables Windows `LongPathsEnabled` support (>260 characters).
- **Safe sync scripts (`run_powershell.bat.tmpl`, `run_windows_terminal.bat.tmpl`, `run_vscode.bat.tmpl`, `run_notepad_plus_plus.bat.tmpl`)** copy managed configs from `~/.config/` into native Windows paths (`Documents\PowerShell`, `Documents\WindowsPowerShell`, OneDrive mirrors, Windows Terminal `LocalState`, `%APPDATA%\Code\User`, and `%APPDATA%\notepad++`). Each script skips missing apps, preserves symlinks, and binary-compares files with `fc /b` before copying.

### PowerShell Functions & Aliases (`dot_config/powershell/`)

`profile.ps1` loads `functions.ps1`, `aliases.ps1`, optional `extras.ps1`, appends `~/.local/bin` to `PATH`, and initializes Starship.

| Category | Aliases | Behavior |
| --- | --- | --- |
| **Navigation** | `~`, `cd-`, `..` .. `......`, `mkcd`, `take` | Jump home, toggle previous dir, ascend 1 to 5 levels, create and enter folder |
| **Quick paths** | `dls`, `docs`, `dt`, `repos`, `archives`, `chezmoiconf`, `powershellconf` | Jump directly to standard user, code, and config directories |
| **Files & listing** | `l`, `ll`, `lsd`, `lsh`, `ff`, `fd`, `cpv`, `mirror`, `touch` | Formatted listings, recursive search, Robocopy copy/mirror, timestamp touch |
| **Networking** | `fastping`, `localip`, `publicip`, `ips`, `flushdns`, `GET`..`OPTIONS` | 30-packet ping, IP lookup, DNS flush, direct HTTP verb wrappers |
| **Time & hashes** | `now`, `unow`, `nowdate`, `nowtime`, `timestamp`, `week`, `weekday`, `md5sum`, `sha1sum`, `sha256sum` | Local/UTC ISO-8601 timestamps, Unix epoch, ISO week, cryptographic file hashes |
| **Development** | `g`, `dk`, `dco`, `ve`, `va`, `ss`, `h`, `hs`, `repeat` | Git/Docker passthroughs, Python venv create/activate, history search, repeat command |
| **System & apps** | `cb`, `cbpaste`, `which`, `path`, `mnt`, `top`, `sysinfo`, `hidefiles`, `showfiles`, `lock`, `reboot`, `poweroff`, `weather`, `forecast` | Clipboard, PATH/mounts, Explorer hidden-file toggle, power actions, weather |

---

## Customization & Local Overrides

- **Toggle features or toolchains:** Edit `[data.features]` or `[data.toolchains]` in `~/.config/chezmoi/chezmoi.toml` (or run `chezmoi init` to re-prompt), then run `chezmoi apply`. `run_onchange_before_install-requirements.sh.tmpl` automatically re-runs whenever switches change.
- **Force desktop or server mode:** Edit `~/.config/chezmoi/chezmoi.toml` and set `server = true` or `server = false` under `[data]`, then run `chezmoi apply`.
- **Automatic system upgrades:** Set `update = true` under `[data.automation]` in `~/.config/chezmoi/chezmoi.toml` to run distro package upgrades during `chezmoi apply`.
- **Per-machine Zsh overrides:** Create `~/.config/zsh/local.zsh` (untracked by chezmoi); `dot_zshrc.tmpl` sources it automatically.
- **Per-machine PowerShell overrides:** Create `extras.ps1` next to your PowerShell profile; `profile.ps1` sources it automatically.

---

## Repository Layout

```text
.
├── .chezmoi.toml.tmpl                    # OS, distro, WSL, server & toolchain detection
├── .chezmoiexternal.toml                 # External Dracula themes & argocd binary
├── .chezmoiignore                        # OS/server filtering + docs exclusion
├── .chezmoitemplates/                    # Shared XDG environment & PATH templates
├── docs/images/                          # README banner and feature diagrams
├── dot_zshenv                            # Bootstraps ZDOTDIR -> ~/.config/zsh
├── dot_config/
│   ├── bat/                              # Dracula theme for bat
│   ├── environment.d/                    # systemd --user 24h locale config
│   ├── ghostty/                          # Ghostty Dracula + FiraCode config
│   ├── lazygit/                          # Dracula TUI theme for LazyGit
│   ├── notepad++/                        # Notepad++ config & Dracula XML theme
│   ├── nvim/                             # Dual-profile Neovim (LazyVim / zero-plugin)
│   ├── powershell/                       # Profile, 60+ functions, aliases & Scoop setup
│   ├── private_mc/                       # Midnight Commander Dracula config
│   ├── starship.toml.tmpl                # Cross-shell Dracula prompt
│   ├── tmux/                             # Zero-plugin Dracula tmux config
│   ├── vscode/                           # VS Code settings
│   ├── windows_terminal/                 # Windows Terminal Dracula + FiraCode config
│   └── zsh/                              # Zsh profile, rc, completions & nudges.zsh
├── dot_local/
│   ├── bin/symlink_qtpaths.tmpl          # Plasma 6 qtpaths -> qtpaths6 shim for xdg-mime
│   └── share/konsole/                    # Konsole Dracula profiles
└── run_*.{sh,ps1,bat}.tmpl               # Linux/KDE/Windows bootstrap & sync scripts
```
