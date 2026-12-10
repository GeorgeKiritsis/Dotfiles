#!/usr/bin/env bash
#
# Link these dotfiles into ~/.config, one folder per tool, plus the zsh
# files into your home folder. Existing configs are moved to
# <name>.backup-<timestamp>, never deleted. Safe to run more than once.

set -euo pipefail

usage() {
  cat <<EOF
Usage: ./install.sh [--deps] [--uninstall] [--dry-run] [-h|--help]

  --deps       Also install the Homebrew formulae and casks this setup uses
  --uninstall  Remove the links and restore the newest backup of each config
  --dry-run    Print what would happen without changing anything
  -h, --help   Show this help
EOF
}

DEPS=0
UNINSTALL=0
DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    --deps) DEPS=1 ;;
    --uninstall) UNINSTALL=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
  esac
done

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

PACKAGES=(
  borders btop fastfetch fish htop kitty nvim
  sketchybar skhd tmux yabai yazi zathura
)

# Files linked into $HOME: "<path in repo>:<name in home>"
HOME_FILES=(
  zsh/zshrc:.zshrc
  zsh/p10k.zsh:.p10k.zsh
)

FORMULAE=(
  koekeishiya/formulae/yabai
  koekeishiya/formulae/skhd
  FelixKratz/formulae/sketchybar
  FelixKratz/formulae/borders
  neovim tmux fish yazi btop fastfetch jq bat fzf
  lua@5.4 switchaudio-osx nowplaying-cli
)

CASKS=(
  kitty
  font-iosevka-term-nerd-font
  font-sketchybar-app-font
)

info() { printf '\033[1;33m==>\033[0m %s\n' "$*"; }
skip() { printf '    %s\n' "$*"; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

# Run a command, or only print it with --dry-run
run() {
  if ((DRY_RUN)); then
    printf '    [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

check_system() {
  [[ "$(uname -s)" == "Darwin" ]] || die "this setup is for macOS only"
  command -v brew >/dev/null 2>&1 ||
    die "Homebrew is not installed, get it from https://brew.sh"
  if ! xcode-select -p >/dev/null 2>&1; then
    info "Xcode Command Line Tools are missing (needed for the bar helpers)"
    skip "install them with: xcode-select --install"
  fi
}

install_deps() {
  info "Installing Homebrew packages"
  local pkg
  for pkg in "${FORMULAE[@]}"; do
    if brew list --formula "${pkg##*/}" >/dev/null 2>&1; then
      skip "${pkg##*/} already installed"
    else
      run brew install "$pkg"
    fi
  done
  for pkg in "${CASKS[@]}"; do
    if brew list --cask "$pkg" >/dev/null 2>&1; then
      skip "$pkg already installed"
    else
      run brew install --cask "$pkg"
    fi
  done
}

install_sbarlua() {
  info "Checking SbarLua"
  if [[ -f "$HOME/.local/share/sketchybar_lua/sketchybar.so" ]]; then
    skip "SbarLua already installed"
    return
  fi
  if ((DRY_RUN)); then
    skip "[dry-run] build SbarLua from https://github.com/FelixKratz/SbarLua"
    return
  fi
  local tmp
  tmp="$(mktemp -d)"
  git clone --depth 1 https://github.com/FelixKratz/SbarLua.git "$tmp/SbarLua"
  make -C "$tmp/SbarLua" install
  rm -rf "$tmp"
}

install_tpm() {
  info "Checking tmux plugin manager"
  local tpm="$HOME/.tmux/plugins/tpm"
  if [[ -d "$tpm" ]]; then
    skip "TPM already installed"
  else
    run git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm"
  fi
}

install_zsh() {
  info "Checking Oh My Zsh and its plugins"
  local omz="$HOME/.oh-my-zsh"
  if [[ -d "$omz" ]]; then
    skip "Oh My Zsh already installed"
  else
    run git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh "$omz"
  fi

  local repo dst
  for repo in romkatv/powerlevel10k:themes/powerlevel10k \
    zsh-users/zsh-autosuggestions:plugins/zsh-autosuggestions \
    zsh-users/zsh-syntax-highlighting:plugins/zsh-syntax-highlighting; do
    dst="$omz/custom/${repo#*:}"
    if [[ -d "$dst" ]]; then
      skip "${dst##*/} already installed"
    else
      run git clone --depth 1 "https://github.com/${repo%%:*}" "$dst"
    fi
  done
}

# Link $1 to $2, moving anything already at $2 to a backup first
link() {
  local src="$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    skip "${dst/#$HOME/~} already linked"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    run mv "$dst" "$dst.backup-$TIMESTAMP"
  fi
  run ln -s "$src" "$dst"
}

link_home() {
  info "Linking zsh files into $HOME"
  local entry
  for entry in "${HOME_FILES[@]}"; do
    link "$REPO_DIR/${entry%%:*}" "$HOME/${entry#*:}"
  done
}

link_configs() {
  info "Linking configs into $CONFIG_DIR"
  local config_real
  config_real="$(cd "$CONFIG_DIR" 2>/dev/null && pwd -P || true)"
  if [[ "$REPO_DIR" == "$config_real" ]]; then
    skip "repo is already $CONFIG_DIR, nothing to link"
    return
  fi

  [[ -d "$CONFIG_DIR" ]] || run mkdir -p "$CONFIG_DIR"

  local name src dst
  for name in "${PACKAGES[@]}"; do
    [[ -d "$REPO_DIR/$name" ]] || continue
    link "$REPO_DIR/$name" "$CONFIG_DIR/$name"
  done
}

# Remove a link that points into this repo and restore the newest backup
unlink_one() {
  local dst="$1" backup
  if [[ -L "$dst" && "$(readlink "$dst")" == "$REPO_DIR"/* ]]; then
    run rm "$dst"
    backup="$(compgen -G "$dst.backup-*" | sort | tail -n 1 || true)"
    if [[ -n "$backup" ]]; then
      run mv "$backup" "$dst"
    fi
  elif [[ -e "$dst" ]]; then
    skip "${dst/#$HOME/~} is not linked to this repo, left alone"
  fi
}

uninstall() {
  info "Removing links and restoring backups"
  local name entry
  for name in "${PACKAGES[@]}"; do
    unlink_one "$CONFIG_DIR/$name"
  done
  for entry in "${HOME_FILES[@]}"; do
    unlink_one "$HOME/${entry#*:}"
  done
  info "Done. Packages installed with --deps were left in place"
}

main() {
  ((DRY_RUN)) && info "Dry run, nothing will be changed"
  if ((UNINSTALL)); then
    uninstall
    return
  fi
  check_system
  ((DEPS)) && install_deps
  install_sbarlua
  install_tpm
  install_zsh
  link_configs
  link_home

  info "Done. Start the services with:"
  skip "yabai --start-service && skhd --start-service"
  skip "brew services start sketchybar && brew services start borders"
  skip "then press prefix + I inside tmux to install its plugins"
}

main
