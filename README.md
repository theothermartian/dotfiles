# dotfiles

My Mac development environment, version-controlled for reproducibility.

## What's tracked

| Package | Config for |
|---------|-----------|
| `zsh/` | `.zshrc`, `.zprofile` — Oh My Zsh, plugins, aliases |
| `github/` | `.gitconfig` — git user config |
| `ghostty/` | Ghostty terminal — theme, keybindings, splits |
| `ohmyposh/` | Oh My Posh prompt — Catppuccin theme |
| `micro/` | Micro editor — settings + 8 Catppuccin colorschemes |
| `yazi/` | Yazi file manager — config + theme |
| `zed/` | Zed editor — settings |
| `tmux/` | `.tmux.conf` — Catppuccin theme via TPM |
| `Brewfile` | All Homebrew formulae and casks |
| `macos.sh` | macOS preferences (Dock auto-hide, instant) |

## Setting up a new machine

See **[new-machine.md](./new-machine.md)** for the complete step-by-step guide (also usable as LLM instructions for one-shot setup).

## Applying on an existing machine

Requires [GNU stow](https://www.gnu.org/software/stow/):

```bash
stow --dir="$HOME/projects/dotfiles" --target="$HOME" zsh github ghostty ohmyposh micro yazi zed tmux
```

The repo lives at `~/projects/dotfiles`, so `--dir` is required (stow's default target would be `~/projects`).
