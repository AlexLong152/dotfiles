#!/usr/bin/env bash
#
# apply.sh — Set up a new Debian-based computer (ideally Linux Mint) from the
# snapshot in ./.dotfiles. The inverse of copy_commit_push.sh.
#
# Run as your normal user:
#     ./apply.sh
#
# Safe to re-run: only missing software is installed (a Neovim too old for
# LazyVim is replaced), and any config that would change is first moved to
# ~/.config-backup-<timestamp>/. sudo is used only to install software or change
# the login shell, so a run with nothing to do needs no password.
#
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

SRC=".dotfiles"
OLD_HOME="/home/alexander" # home directory hard-coded in the saved configs
NVIM_VERSION="0.11.6"      # version to install
NVIM_MIN="0.11.2"          # oldest version LazyVim supports; apt's is too old
BACKUP="$HOME/.config-backup-$(date '+%Y%m%d-%H%M%S')"
WARNINGS=()

info() { printf '\n==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; WARNINGS+=("$*"); }
have() { command -v "$1" >/dev/null 2>&1; }

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as your normal user, not root." >&2
  exit 1
fi
if ! have apt-get; then
  echo "apt-get not found: this script needs a Debian-based distro." >&2
  exit 1
fi
if [ ! -d "$SRC" ]; then
  echo "$SRC not found: run copy_commit_push.sh on the old computer first." >&2
  exit 1
fi

TMP="$(mktemp -d)"
chmod 755 "$TMP" # lets apt's sandbox user read the downloaded .deb
trap 'rm -rf "$TMP"' EXIT

ARCH="$(dpkg --print-architecture)"

# --- Packages ----------------------------------------------------------------
info "Packages"
installed() { [ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" = installed ]; }

# apt_install <package or .deb file>...
# Installs only the packages that are not installed yet; does nothing (no
# apt-get, no sudo) if all are. Refreshes the package lists at most once, and
# only when something gets installed.
UPDATED=""
apt_install() {
  local arg pkg todo=()
  for arg in "$@"; do
    pkg="$arg"
    if [[ "$arg" == *.deb ]]; then
      pkg="$(dpkg-deb -f "$arg" Package 2>/dev/null)" || pkg=""
    fi
    if [ -n "$pkg" ] && installed "$pkg"; then
      echo "already installed: $pkg"
    else
      todo+=("$arg")
    fi
  done
  if [ "${#todo[@]}" -eq 0 ]; then
    return 0
  fi
  if [ -z "$UPDATED" ]; then
    sudo apt-get update || warn "apt-get update reported errors"
    UPDATED=1
  fi
  sudo apt-get install -y "${todo[@]}"
}

packages=(
  ca-certificates curl wget unzip git rsync
  zsh direnv terminator python3-requests
  xclip fzf ripgrep fd-find build-essential fontconfig dconf-cli
)
# Keep a zathura that was built from source instead of adding apt's beside it.
zathura_path="$(command -v zathura || true)"
if [ -z "$zathura_path" ] || [ "$zathura_path" = /usr/bin/zathura ]; then
  packages+=(zathura zathura-pdf-poppler)
fi

missing=()
for pkg in "${packages[@]}"; do
  installed "$pkg" || missing+=("$pkg")
done
if [ "${#missing[@]}" -eq 0 ]; then
  echo "already installed"
else
  echo "missing: ${missing[*]}"
  apt_install "${missing[@]}"
fi

# Nice to have, but not packaged on every distro.
if ! have sc-im && ! installed sc-im; then
  if apt-cache show sc-im >/dev/null 2>&1; then
    apt_install sc-im || warn "sc-im not installed (nvim uses it for .csv files)"
  else
    warn "sc-im not available from apt (nvim uses it for .csv files)"
  fi
fi

# --- Google Chrome -----------------------------------------------------------
info "Google Chrome"
if have google-chrome || installed google-chrome-stable; then
  echo "already installed"
else
  # The .deb also adds Google's apt repo, so Chrome updates with the system.
  deb="google-chrome-stable_current_$ARCH.deb"
  if curl -fL --retry 3 -o "$TMP/$deb" "https://dl.google.com/linux/direct/$deb" &&
    apt_install "$TMP/$deb"; then
    echo "installed"
  else
    warn "Google Chrome was not installed"
  fi
fi

# --- Font --------------------------------------------------------------------
info "Adobe Source Code Pro"
# Plain grep (not -q): -q exits early and can fail fc-list under pipefail.
if fc-list | grep -i 'SourceCodePro-Medium\.' >/dev/null; then
  echo "already installed"
else
  rm -rf /tmp/adodefont # leftovers make unzip stop and ask about overwriting
  bash ./InstallAdobeSourceCodePro.sh || warn "Adobe Source Code Pro was not installed"
fi

# --- Neovim ------------------------------------------------------------------
info "Neovim"
nvim_now="$(nvim --version 2>/dev/null | sed -n '1s/^NVIM v//p' || true)"
if [ -n "$nvim_now" ] && dpkg --compare-versions "${nvim_now%%-*}" ge "$NVIM_MIN"; then
  echo "already installed ($nvim_now)"
else
  case "$ARCH" in
    amd64) nvim_dir="nvim-linux-x86_64" ;;
    arm64) nvim_dir="nvim-linux-arm64" ;;
    *) nvim_dir="" ;;
  esac
  url="https://github.com/neovim/neovim/releases/download/v$NVIM_VERSION/$nvim_dir.tar.gz"
  if [ -n "$nvim_dir" ] &&
    curl -fL --retry 3 -o "$TMP/nvim.tar.gz" "$url" &&
    tar -xzf "$TMP/nvim.tar.gz" -C "$TMP" &&
    sudo rm -rf "/opt/$nvim_dir" &&
    sudo cp -r "$TMP/$nvim_dir" /opt/ &&
    sudo chown -R root:root "/opt/$nvim_dir" &&
    sudo ln -sfn "/opt/$nvim_dir/bin/nvim" /usr/local/bin/nvim; then
    echo "installed $NVIM_VERSION"
  else
    warn "Neovim $NVIM_VERSION was not installed"
  fi
fi

# --- Claude Code -------------------------------------------------------------
info "Claude Code"
# The native installer puts it in ~/.local/bin, which may not be on PATH yet.
if have claude || [ -x "$HOME/.local/bin/claude" ]; then
  echo "already installed"
elif curl -fsSL --retry 3 -o "$TMP/claude-install.sh" https://claude.ai/install.sh &&
  bash "$TMP/claude-install.sh"; then
  echo "installed"
else
  warn "Claude Code was not installed"
fi

# --- Config files ------------------------------------------------------------
info "Applying configs"

# apply_config <name in .dotfiles> <destination>
apply_config() {
  local name="$1" dest="$2" new="$TMP/new/$1"
  if [ ! -e "$SRC/$name" ]; then
    warn "$SRC/$name not found, skipped"
    return
  fi

  mkdir -p "$TMP/new"
  cp -r "$SRC/$name" "$new"
  # Point hard-coded home paths at this user's home (text files only).
  if [ "$HOME" != "$OLD_HOME" ]; then
    { grep -rIlZ -- "$OLD_HOME/" "$new" || true; } |
      xargs -0 -r sed -i "s|$OLD_HOME/|$HOME/|g"
  fi

  if [ -e "$dest" ] && diff -r --exclude=__pycache__ "$new" "$dest" >/dev/null 2>&1; then
    echo "unchanged: $dest"
  else
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      mkdir -p "$BACKUP"
      mv "$dest" "$BACKUP/$name"
      echo "backed up: $dest -> $BACKUP/$name"
    fi
    mkdir -p "$(dirname "$dest")"
    cp -r "$new" "$dest"
    echo "applied: $dest"
  fi

  # Recreate the symlink copy_commit_push.sh reads from (git doesn't track these).
  if [ ! -e "$name" ] && [ ! -L "$name" ]; then
    ln -s "$dest" "$name"
  fi
}

apply_config deksktop.zshrc "$HOME/.zshrc"
apply_config nvim "$HOME/.config/nvim"
apply_config terminator "$HOME/.config/terminator"
apply_config zathura "$HOME/.config/zathura"

# --- Cinnamon keybindings ----------------------------------------------------
info "Cinnamon keybindings"
KEYS="$SRC/cinnamon-keybindings.dconf"
KEYS_PATH="/org/cinnamon/desktop/keybindings/"
if ! have cinnamon; then
  echo "Cinnamon not installed, skipped"
elif [ ! -f "$KEYS" ]; then
  warn "$KEYS not found, skipped (run copy_commit_push.sh on the old computer)"
else
  # Load through the session bus; start a temporary one if there is none (SSH).
  run=()
  [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ] || run=(dbus-run-session --)
  if "${run[@]}" dconf dump "$KEYS_PATH" >"$TMP/old-keys.dconf" &&
    "${run[@]}" dconf load "$KEYS_PATH" <"$KEYS"; then
    if [ -s "$TMP/old-keys.dconf" ] && ! cmp -s "$TMP/old-keys.dconf" "$KEYS"; then
      mkdir -p "$BACKUP"
      cp "$TMP/old-keys.dconf" "$BACKUP/cinnamon-keybindings.dconf"
      echo "backed up: old keybindings -> $BACKUP/cinnamon-keybindings.dconf"
    fi
    echo "applied"
  else
    warn "Cinnamon keybindings were not applied"
  fi
fi

# --- Login shell -------------------------------------------------------------
info "Login shell"
user="$(id -un)"
zsh_path="$(command -v zsh)"
shell_now="$(getent passwd "$user" | cut -d: -f7)"
if [ "$(readlink -f "$shell_now")" = "$(readlink -f "$zsh_path")" ]; then
  echo "already zsh"
elif sudo chsh -s "$zsh_path" "$user"; then
  echo "set to $zsh_path"
else
  warn "Login shell was not changed to zsh"
fi

# --- Summary -----------------------------------------------------------------
[ -x "$HOME/env/bin/python3" ] || warn "~/env missing: nvim and zsh aliases expect a Python venv there (UltiSnips needs pynvim in it)"
[ -d "$HOME/.config/UltiSnips" ] || warn "~/.config/UltiSnips missing: snippets are not in this repo"
[ -d "$HOME/.nvm" ] || have node || warn "Node.js missing: needed for pyright"
have latexmk || warn "latexmk missing: needed for LaTeX in nvim"

info "Done. Log out and back in to pick up the shell and keybindings."
if [ "${#WARNINGS[@]}" -gt 0 ]; then
  echo "Needs attention:"
  printf '  - %s\n' "${WARNINGS[@]}"
fi
