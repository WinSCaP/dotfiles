# -----------------------------------------------------------------------------
# Interactive Teaching Nudges & Tool Cheat Sheet
# -----------------------------------------------------------------------------
# Philosophy: when you reach for a legacy command out of habit, print a short
# Dracula-colored hint pointing at the modern tool, then still run the original
# command so your workflow never breaks.
#
# Toggle anytime in a session:  nudges off  |  nudges on
# Browse cheat sheet anytime:   cheats      |  cheats tmux  |  learn rg
# -----------------------------------------------------------------------------

: "${NUDGES_ENABLED:=1}"

nudges() {
    case "${1:-status}" in
        on|1|true)
            NUDGES_ENABLED=1
            print -P "%F{#50fa7b}nudges enabled%f"
            ;;
        off|0|false)
            NUDGES_ENABLED=0
            print -P "%F{#ffb86c}nudges disabled for this session%f"
            ;;
        *)
            if (( NUDGES_ENABLED )); then
                print -P "nudges: %F{#50fa7b}on%f (run 'nudges off' to mute)"
            else
                print -P "nudges: %F{#ff5555}off%f (run 'nudges on' to enable)"
            fi
            ;;
    esac
}

# Only print a hint in interactive terminals with no piped stdin/stdout/stderr
_nudge() {
    local modern_cmd="$1"
    local tip="$2"
    (( NUDGES_ENABLED )) || return 0
    [[ -o interactive && -t 0 && -t 1 && -t 2 ]] || return 0
    (( $+commands[$modern_cmd] )) || return 0
    print -u2 -P "%F{#bd93f9}▸ tip:%f %F{#8be9fd}${modern_cmd}%f %F{#6272a4}— ${tip}%f"
}

# Legacy -> modern wrappers (run the real original command afterwards)
# Clear any distro-provided aliases (e.g. Fedora's colorgrep/colorls/vi) and
# use `function <name>` so zsh never expands aliases while parsing headers.
unalias cat grep find ls vim vi nano cd git 2>/dev/null || true

function cat {
    _nudge bat "try: bat <file>  (or bat -p for plain, bat -l json for syntax)"
    command cat "$@"
}

function grep {
    _nudge rg "try: rg '<pattern>'  (rg -i case-insensitive, rg -t py filetype)"
    command grep --color=auto "$@"
}

function find {
    _nudge fd "try: fd <name>  (fd -e conf by ext, fd -t d dirs only)"
    command find "$@"
}

function ls {
    _nudge eza "try: eza --icons --group-directories-first  (eza -la --git, eza --tree -L 2)"
    command ls --color=auto "$@"
}

function vim {
    _nudge nvim "try: nvim <file>  (Space opens which-key on desktop)"
    if (( $+commands[vim] )); then
        command vim "$@"
    else
        command nvim "$@"
    fi
}

function vi {
    _nudge nvim "try: nvim <file>"
    if (( $+commands[vi] )); then
        command vi "$@"
    else
        command nvim "$@"
    fi
}

function nano {
    _nudge nvim "try: nvim <file>  (i=insert, Esc=normal, :wq=save & quit)"
    if (( $+commands[nano] )); then
        command nano "$@"
    else
        command nvim "$@"
    fi
}

# Smart cd nudge: triggers on directory arguments (skips bare cd, cd -, cd ., cd .., cd ~)
function cd {
    if [[ $# -eq 1 && "$1" != "." && "$1" != ".." && "$1" != "-" && "$1" != "~" ]]; then
        _nudge zoxide "try: z <partial-name>  or  zi (interactive fzf directory jump)"
    fi
    builtin cd "$@"
}

# Smart git nudge: only triggers when cloning a GitHub URL
function git {
    if [[ "${1:-}" == "clone" && "${2:-}" == *github.com* ]]; then
        _nudge gh "try: gh repo clone owner/repo  (also: gh pr list, gh status, lazygit)"
    fi
    command git "$@"
}

# Convenience: genuine shortcuts (not shadowing legacy commands)
alias dirs='dirs -v'
alias ip='ip -color=auto'
(( $+commands[kubectl] )) && alias k='kubectl'

# -----------------------------------------------------------------------------
# Interactive Cheat Sheet (`cheats` / `learn`)
# -----------------------------------------------------------------------------
cheats() {
    local query="${1:-}"
    local sheet
    read -r -d '' sheet <<'EOF' || true
gh      | gh auth login                         | Authenticate GitHub CLI
gh      | gh status                             | Show your assigned issues, PRs & notifications
gh      | gh repo clone owner/repo              | Clone a GitHub repo cleanly
gh      | gh pr list / gh pr view --web         | List or open pull requests
gh      | gh pr checkout <num>                  | Check out a PR locally
gh      | gh pr create --fill                   | Create a PR from commits
gh      | gh run watch                          | Watch a GitHub Actions workflow live
nvim    | nvim <file>                           | Open file in Neovim (Space = leader / which-key)
nvim    | i / Esc / :w / :q / :wq / :q!         | Insert, normal, save, quit, force quit
nvim    | <Space><Space> / <Space>ff            | Find files (LazyVim snacks picker)
nvim    | <Space>/ or <Space>sg                 | Live ripgrep across project (LazyVim)
nvim    | <Space>e                              | Toggle file explorer (LazyVim)
nvim    | <Space>gg                             | Open lazygit inside Neovim (LazyVim)
nvim    | <Space>?                              | Show buffer keymaps via which-key
nvim    | :LazyExtras                           | Enable language packs (PHP, Rust, Docker, etc.)
tmux    | tmux new -s <name>                    | Start a named tmux session
tmux    | tmux ls / tmux attach -t <name>       | List or reattach to a session
tmux    | Ctrl-b d                              | Detach (keeps session running on servers!)
tmux    | Ctrl-b |  or  Ctrl-b -                | Split pane vertically or horizontally
tmux    | Ctrl-b h/j/k/l                        | Move between panes (vim keys)
tmux    | Ctrl-b H/J/K/L                        | Resize current pane
tmux    | Ctrl-b c / n / p / ,                  | New window, next, prev, rename window
tmux    | Ctrl-b [  (v select, y copy, q exit)  | Scrollback & vi copy mode (OSC 52 clipboard)
tmux    | Ctrl-b z                              | Zoom/unzoom current pane fullscreen
tmux    | Ctrl-b r                              | Reload tmux.conf
fzf     | Ctrl-R                                | Fuzzy search shell command history
fzf     | Ctrl-T                                | Fuzzy insert file path (with bat preview)
fzf     | Alt-C                                 | Fuzzy cd into subdirectory (with eza preview)
fzf     | nvim $(fzf)                           | Pick a file and open in Neovim
fzf     | cmd **<Tab>                           | Trigger fzf completion for paths/PIDs/hosts
zoxide  | z <keyword>                           | Jump to your most frequent matching directory
zoxide  | zi                                    | Interactive fzf jump through visited folders
zoxide  | z -                                   | Jump back to previous directory
zoxide  | zoxide query -ls                      | See your ranked directory database
bat     | bat <file>                            | Syntax-highlighted file viewer with paging
bat     | bat -p <file>                         | Plain output (no line numbers/decorations)
bat     | bat -l json / bat -l yaml             | Force language syntax highlighting
bat     | bat -d / git diff | bat -l diff       | Highlight diffs
bat     | <cmd> --help | bat -pl help           | Colorize any command's --help output
rg      | rg 'pattern'                          | Fast recursive regex search (respects .gitignore)
rg      | rg -i 'pattern'                       | Case-insensitive search
rg      | rg -F 'literal[str]'                  | Fixed-string (non-regex) search
rg      | rg -t py 'pattern' / rg -g '*.conf'   | Filter by file type or glob
rg      | rg --hidden -u 'pattern'              | Include hidden / gitignored files
rg      | rg -l 'pattern'                       | Print matching filenames only
fd      | fd <name>                             | Fast recursive file finder (respects .gitignore)
fd      | fd -e lua / fd -e conf                | Find files by extension
fd      | fd -t f / fd -t d                     | Files only / directories only
fd      | fd -H -I <name>                       | Include hidden & ignored files
fd      | fd -e log -x rm {}                    | Execute command on each match
eza     | eza --icons --group-directories-first | Modern colorized directory listing
eza     | eza -la --icons --git                 | Long list with hidden files & git status
eza     | eza --tree --level=2 --icons          | Tree view (2 levels deep)
lazygit | lazygit                               | Interactive TUI for staging, commits, rebasing
EOF

    if [[ -t 0 && -t 1 ]] && (( $+commands[fzf] )); then
        printf '%s\n' "$sheet" | fzf \
            --query="$query" \
            --header="Tool Cheat Sheet (type to filter, Esc to close)" \
            --prompt="cheats> " \
            --no-preview >/dev/null || true
    elif [[ -n "$query" ]]; then
        printf '%s\n' "$sheet" | command grep -i -- "$query"
    elif [[ -t 1 ]] && (( $+commands[bat] )); then
        printf '%s\n' "$sheet" | bat --plain --language=tsv
    else
        printf '%s\n' "$sheet"
    fi
}

alias learn='cheats'
