# dotfiles

Personal dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Cross-platform: **macOS** and **Linux**.

## Fresh machine

### 1. Prerequisites (one-time)

A brand-new machine has no `git`, so you can't clone yet.

**macOS** — install the Command Line Tools (this is where `git` comes from).
Run this and finish the GUI installer that appears:

```sh
xcode-select --install
```

**Linux** — install git with your package manager, e.g.
`sudo apt install -y git` / `sudo dnf install -y git` / `sudo pacman -S git`.

(No GitHub login needed if this repo is public — cloning over HTTPS is anonymous.
Login/SSH is only required to *push*, or if you make the repo private.)

### 2. Clone and bootstrap

```sh
git clone https://github.com/<you>/dotfiles.git ~/dotfiles
~/dotfiles/bootstrap.sh
exec zsh
```

`bootstrap.sh` is idempotent — safe to re-run any time. It:

1. Installs packages (Homebrew + `Brewfile` on macOS; apt/dnf/pacman on Linux),
   including `ripgrep` and `uv` (Python).
2. Installs Oh My Zsh, Powerlevel10k, zsh plugins, Claude Code, and QMK
   (keyboard firmware CLI + compilers + `~/qmk_firmware`, about 4.5 GB on disk).
3. Symlinks configs into `$HOME` with Stow (shared packages + the current OS package).

After first run (macOS): open **iTerm2**, set its font to **Monaspace Neon** (the
`-nf` build, so icons render), and run *iTerm2 → Make iTerm2 Default Term*. See
[`iterm2/README.md`](iterm2/README.md) to make its settings version-controlled.
Then turn on *Settings → Profiles → Default → General → Load shell integration
automatically*: it lets iTerm2 switch to the **Vim** dynamic profile
(`iterm2/DynamicProfiles/vim.json`) while `vim` runs, which makes **⌘C copy the
Vim visual selection**.

**Karabiner-Elements** (macOS) maps **Caps Lock → Hyper (⌃⌥⇧⌘) when held,
normal Caps Lock when tapped**. On first launch approve its driver extension and grant
*Input Monitoring* to `karabiner_grabber` / `karabiner_observer` in
System Settings → Privacy & Security. Config lives in
`macos/.config/karabiner/karabiner.json` (the whole dir is stowed, because
Karabiner rewrites the file in place). Edits made in the Karabiner UI land
straight in the repo — just commit them.

Fonts installed (GitHub's type system): **Monaspace** (code), **Mona Sans**
(body), **Hubot Sans** (display).

## Vim

Plain Vim with no plugins, so the same habits work on any machine or server.
The system Vim is enough (macOS ships 9.x). Two files:

- `vim/.vimrc`: the commented config.
- `vim/.vim/colors/github.vim`: a GitHub-inspired (Primer) colorscheme with
  dark and light variants (`set background=light` to switch).

To use them elsewhere, copy them to `~/.vimrc` and `~/.vim/colors/`. For native
Vim on Windows, use `~/_vimrc` and `~/vimfiles/colors/`. Without the colours
file, the config falls back to the built-in `habamax` scheme.

| Key | Does |
|---|---|
| `<Space>e` / `-` | file tree: netrw sidebar / netrw in this window |
| `<Space>/ pattern` | project search (ripgrep if present) → quickfix list |
| `<Space>*` | search the word under the cursor |
| `]q` / `[q` | next / previous search result |
| `:find *part<Tab>` | open a file by name |
| `gcc` / `gc` (visual) | toggle comment |
| `<C-h/j/k/l>` | move between windows |
| `<Space>-` / `<Space>\|` | split below / right |
| `<S-h>` / `<S-l>` | previous / next buffer (`<Space>bd` closes) |
| `<Space>ur` | clear search highlight |
| `⌘C` (visual) / `"+y` | copy to the macOS clipboard (yank/delete never touch it) |

Kept from LazyVim's defaults: highlight on yank, cursorline, bar cursor in
insert mode, a popup menu for `:` completion, `q` to close help/quickfix,
wrap + spell in Markdown and commit messages, auto-reload of changed files,
and creating missing folders on `:w`.

## Layout

```
dotfiles/
├── bootstrap.sh        # installer
├── Brewfile            # macOS packages
├── zsh/.zshrc          # shared shell config
├── p10k/.p10k.zsh      # Powerlevel10k prompt
├── vim/               # plain Vim, no plugins: .vimrc + .vim/colors/github.vim
├── claude/.claude/     # Claude Code settings.json
├── qmk/               # QMK userspace: GMMK Pro keymap (see qmk/README.md)
├── iterm2/             # iTerm2 prefs (loaded via PrefsCustomFolder, not stowed)
├── macos/              # macOS-only — stowed only on Darwin (zsh conf.d, Karabiner)
└── linux/              # Linux-only  — stowed only on Linux
```

Each top-level folder is a **Stow package** whose contents mirror `$HOME`.
`stow zsh` links `zsh/.zshrc` → `~/.zshrc`, and so on.

## How per-OS config stays clean

The shared `.zshrc` never contains OS `if/else` branches. Instead it sources
every `*.zsh` in `~/.config/zsh/conf.d/`. The `macos/` and `linux/` packages
each drop one file there, and only the current OS's package is stowed. To add
OS-specific behavior, edit that package's `conf.d` file — nothing shared changes.

Machine-local or secret settings go in `~/.zshrc.local` (untracked).

## Everyday use

```sh
stow <pkg>            # link a package into $HOME       (run from ~/dotfiles)
stow -D <pkg>         # unlink it
stow -R <pkg>         # re-link after adding files
```

Add a new config (e.g. tmux):

```sh
mkdir -p ~/dotfiles/tmux
mv ~/.tmux.conf ~/dotfiles/tmux/.tmux.conf
cd ~/dotfiles && stow tmux
```

Then commit and push — the file is now tracked.
