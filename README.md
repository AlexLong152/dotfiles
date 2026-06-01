# dotfiles

Backup of my personal config files.

The top-level entries in this directory are **symlinks** to the live configs:

| Symlink           | Target                  |
| ----------------- | ----------------------- |
| `deksktop.zshrc`  | `~/.zshrc`              |
| `nvim/`           | `~/.config/nvim/`       |
| `terminator/`     | `~/.config/terminator/` |
| `zathura/`        | `~/.config/zathura/`    |

Because git can't store the *contents* of a symlink, [`copy.sh`](copy.sh)
dereferences each link and copies the real files into the hidden
[`.dotfiles/`](.dotfiles) folder, then commits it.

## Updating the snapshot

```sh
./copy.sh
git push
```
