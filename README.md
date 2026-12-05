# dotfiles

Backup of my personal config files.

The top-level entries in this directory are **symlinks** to the live configs:

| Symlink           | Target                  |
| ----------------- | ----------------------- |
| `deksktop.zshrc`  | `~/.zshrc`              |
| `nvim/`           | `~/.config/nvim/`       |
| `terminator/`     | `~/.config/terminator/` |
| `zathura/`        | `~/.config/zathura/`    |

Because git can't store the *contents* of a symlink, [`copy_commit_push.sh`](copy_commit_push.sh)
dereferences each link and copies the real files into the hidden
[`.dotfiles/`](.dotfiles) folder, then commits and pushes it.

Cinnamon keyboard shortcuts live in dconf's binary database rather than a config
file, so `copy_commit_push.sh` exports them to `.dotfiles/cinnamon-keybindings.dconf`.

## Updating the snapshot

```sh
./copy_commit_push.sh
```

## Restoring Cinnamon keybindings

From the repo root:

```sh
dconf load /org/cinnamon/desktop/keybindings/ < .dotfiles/cinnamon-keybindings.dconf
```
