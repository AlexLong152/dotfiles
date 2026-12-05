#!/usr/bin/env bash
#
# copy_commit_push.sh — Snapshot live configs into ./.dotfiles, commit and push.
#
# The entries in this directory (deksktop.zshrc, nvim, terminator, zathura) are
# symlinks pointing at the live configs under ~ and ~/.config. Git cannot store
# symlink *contents*, so this script dereferences each symlink and copies the
# real files into the hidden ./.dotfiles folder, then commits and pushes the result.
#
# Re-run this whenever you want to capture the current state of your configs:
#     ./copy_commit_push.sh
#
set -euo pipefail

# Always operate relative to this script's own directory.
cd "$(dirname "$(readlink -f "$0")")"

DEST=".dotfiles"
mkdir -p "$DEST"

# Symlinks in this directory to snapshot. Names are preserved inside .dotfiles/.
LINKS=(deksktop.zshrc nvim terminator zathura)

for name in "${LINKS[@]}"; do
  if [ ! -e "$name" ]; then
    echo "skip: '$name' not found"
    continue
  fi
  if [ -d "$name" ]; then
    # Directory: mirror it, following symlinks (-L), pruning deleted files (--delete).
    rsync -aL --delete \
      --exclude='__pycache__/' \
      --exclude='*.pyc' \
      "$name/" "$DEST/$name/"
  else
    # Regular file (via symlink): copy the dereferenced contents.
    cp -fL "$name" "$DEST/$name"
  fi
  echo "snapshot: $name"
done

# Cinnamon keybindings live in dconf (binary), so export them as text.
dconf dump /org/cinnamon/desktop/keybindings/ > "$DEST/cinnamon-keybindings.dconf"
echo "snapshot: cinnamon-keybindings"

# Stage everything that isn't gitignored (the snapshot, this script, etc.).
git add -A

if git diff --cached --quiet; then
  echo "No changes to commit."
else
  git commit -m "$(date '+%Y-%m-%d %H:%M:%S')"
fi

# Push even when nothing was committed, in case earlier commits are unpushed.
git push
