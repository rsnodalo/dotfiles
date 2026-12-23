#!/usr/bin/env bash
# ============================================================================
#  bootstrap.sh — set up a machine from this dotfiles repo.
#  Idempotent (safe to re-run). Works on macOS and Linux.
#
#  Usage:   git clone <repo> ~/dotfiles && ~/dotfiles/bootstrap.sh
# ============================================================================
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }

detect_os() {
  case "$(uname -s)" in
    Darwin) echo macos ;;
    Linux)  echo linux ;;
    *) echo "Unsupported OS: $(uname -s)" >&2; exit 1 ;;
  esac
}
OS="$(detect_os)"

# ---- package installation --------------------------------------------------
ensure_xcode_clt() {
  # Command Line Tools provide git + compilers. On a fresh Mac they're absent.
  if xcode-select -p >/dev/null 2>&1; then
    log "Xcode Command Line Tools present"
  else
    log "Installing Xcode Command Line Tools (git + compilers)"
    xcode-select --install || true
    warn "A GUI installer opened. Finish it, then re-run this script."
    exit 1
  fi
}

install_packages_macos() {
  ensure_xcode_clt
  if ! command -v brew >/dev/null 2>&1; then
    log "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  log "Installing packages from Brewfile"
  brew bundle --file="$DOTFILES/Brewfile"
}

install_packages_linux() {
  log "Installing packages via system package manager"
  if   command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y stow zsh vim git curl ripgrep
  elif command -v dnf    >/dev/null 2>&1; then
    sudo dnf install -y stow zsh vim-enhanced git curl ripgrep
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm stow zsh vim git curl ripgrep
  else
    warn "No supported package manager (apt/dnf/pacman). Install stow, zsh, vim, git manually."
  fi
}

# uv isn't packaged in most distro repos; use Astral's official installer.
# It drops uv + uvx into ~/.local/bin (already on PATH via .zshrc), and
# UV_NO_MODIFY_PATH stops it from editing shell rc files we manage here.
install_uv() {
  [[ "$OS" == macos ]] && return # handled by Brewfile
  command -v uv >/dev/null 2>&1 && { log "uv already installed"; return; }
  log "Installing uv"
  curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh \
    || warn "uv install failed; see https://docs.astral.sh/uv/getting-started/installation/"
}

# ---- QMK (keyboard firmware) -----------------------------------------------
# QMK's official installer: CLI (a uv tool in ~/.local/bin) + compilers and
# flashing tools. It wipes and re-downloads those on every run, so only run it
# when qmk is missing; to upgrade, run it by hand. Then `qmk setup` clones
# qmk_firmware (~2.7 GB) and QMK is pointed at this repo's userspace (qmk/).
install_qmk() {
  if command -v qmk >/dev/null 2>&1; then
    log "QMK CLI already installed"
  else
    log "Installing QMK CLI + toolchains"
    local args=(--confirm --skip-uv)               # uv is installed above
    [[ "$OS" == macos ]] && args+=(--skip-package-manager) # deps are in the Brewfile
    curl -fsSL https://install.qmk.fm | sh -s -- "${args[@]}" \
      || { warn "QMK install failed; see https://docs.qmk.fm/newbs_getting_started"; return; }
    export PATH="$HOME/.local/bin:$PATH"
  fi
  if [[ ! -d "$HOME/qmk_firmware" ]]; then
    log "Cloning qmk_firmware (~2.7 GB)"
    qmk setup --yes || { warn "qmk setup failed; re-run it by hand"; return; }
  fi
  qmk config user.overlay_dir="$DOTFILES/qmk" \
    user.keyboard=gmmk/pro/rev1/ansi user.keymap=rsnodalo >/dev/null
  log "QMK userspace: $DOTFILES/qmk"
}

# ---- zsh ecosystem ---------------------------------------------------------
install_oh_my_zsh() {
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    log "Oh My Zsh already present"
  else
    log "Installing Oh My Zsh"
    RUNZSH=no KEEP_ZSHRC=yes CHSH=no \
      sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  fi
}

clone_or_update() { # $1 = repo url, $2 = destination
  if [[ -d "$2/.git" ]]; then
    git -C "$2" pull --ff-only --quiet 2>/dev/null || warn "could not update $2"
  else
    git clone --depth=1 "$1" "$2"
  fi
}

install_zsh_extras() {
  log "Installing Powerlevel10k + plugins"
  clone_or_update https://github.com/romkatv/powerlevel10k.git            "$ZSH_CUSTOM/themes/powerlevel10k"
  clone_or_update https://github.com/zsh-users/zsh-autosuggestions.git     "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
  clone_or_update https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
}

# ---- Claude Code -----------------------------------------------------------
install_claude_code() {
  if command -v claude >/dev/null 2>&1 || [[ -x "$HOME/.local/bin/claude" ]]; then
    log "Claude Code already installed"
  else
    log "Installing Claude Code"
    curl -fsSL https://claude.ai/install.sh | bash
  fi
}

# ---- stow ------------------------------------------------------------------
backup_if_real_file() { # move aside a real (non-symlink) file so stow won't refuse
  if [[ -e "$1" && ! -L "$1" ]]; then
    warn "backing up existing $1 -> $1.pre-dotfiles"
    mv "$1" "$1.pre-dotfiles"
  fi
}

stow_packages() {
  if ! command -v stow >/dev/null 2>&1; then
    warn "stow not installed; skipping symlinks"
    return
  fi
  backup_if_real_file "$HOME/.zshrc"
  backup_if_real_file "$HOME/.p10k.zsh"
  backup_if_real_file "$HOME/.vimrc"

  # Ensure ~/.claude exists as a real dir so Stow links only settings.json,
  # not the whole directory (which Claude fills with local state).
  mkdir -p "$HOME/.claude"
  # Same for ~/.vim: link only colors/, since Vim writes undo/swap files there.
  mkdir -p "$HOME/.vim"

  local shared=(zsh p10k vim claude)
  log "Stowing shared packages: ${shared[*]}"
  stow --dir="$DOTFILES" --target="$HOME" --restow "${shared[@]}"

  if [[ "$OS" == macos ]]; then
    # Karabiner rewrites karabiner.json in place, which breaks a file symlink.
    # Stow must link the whole ~/.config/karabiner dir, so move aside any real
    # dir Karabiner created on an earlier launch.
    backup_if_real_file "$HOME/.config/karabiner"
  fi

  if [[ -d "$DOTFILES/$OS" ]]; then
    log "Stowing OS package: $OS"
    stow --dir="$DOTFILES" --target="$HOME" --restow "$OS"
  fi
}

# ---- iTerm2 ----------------------------------------------------------------
# Point iTerm2 at a repo-tracked prefs folder so its config (font, colors,
# profiles) is version-controlled and restored on every machine.
configure_iterm2() {
  [[ "$OS" == macos ]] || return
  local pref_dir="$DOTFILES/iterm2"
  mkdir -p "$pref_dir"
  defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$pref_dir"
  defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
  log "iTerm2 will load/save preferences in $pref_dir"

  # Dynamic profiles (e.g. "Vim": ⌘C copies the Vim visual selection). iTerm2
  # reads them from its own folder, so link each one there.
  local dyn="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
  mkdir -p "$dyn"
  for f in "$pref_dir"/DynamicProfiles/*.json; do
    [[ -e "$f" ]] && ln -sfn "$f" "$dyn/$(basename "$f")"
  done
  warn "Turn on Settings > Profiles > Default > General > 'Load shell integration automatically'"
  warn "(lets iTerm2 switch to the Vim profile while vim runs)."
  warn "First launch: set font to 'Monaspace Neon' (NF build), run iTerm2 > Make iTerm2 Default Term,"
  warn "and enable Settings > General > Settings > 'Save changes to folder when iTerm2 quits'."
}

# ---- Karabiner-Elements ----------------------------------------------------
# Config is stowed from macos/.config/karabiner. macOS requires the driver and
# permissions to be approved by hand — scripts can't grant them.
configure_karabiner() {
  [[ "$OS" == macos ]] || return
  [[ -d "/Applications/Karabiner-Elements.app" ]] || { warn "Karabiner-Elements not installed; skipping"; return; }
  if ! pgrep -q karabiner_console_user_server; then
    log "Launching Karabiner-Elements (first-run permission prompts)"
    open -a "Karabiner-Elements" || true
    warn "Karabiner: approve the driver extension and grant Input Monitoring to"
    warn "karabiner_grabber + karabiner_observer in System Settings > Privacy & Security."
  else
    log "Karabiner-Elements running — Caps Lock is Hyper (hold) / Caps Lock (tap)"
  fi
}

# ---- main ------------------------------------------------------------------
main() {
  log "Bootstrapping from $DOTFILES  (os: $OS)"
  case "$OS" in
    macos) install_packages_macos ;;
    linux) install_packages_linux ;;
  esac
  install_oh_my_zsh
  install_zsh_extras
  install_claude_code
  install_uv
  install_qmk
  stow_packages
  configure_iterm2
  configure_karabiner

  log "Done. Start a new shell:  exec zsh"
  if [[ "$OS" == linux && "${SHELL:-}" != *zsh ]]; then
    warn 'Make zsh your default shell:  chsh -s "$(command -v zsh)"'
  fi
}

main "$@"
