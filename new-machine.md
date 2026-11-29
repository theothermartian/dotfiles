# New Mac Setup Guide

> **For LLMs:** This file is a complete, ordered instruction set to reproduce this Mac setup on a fresh machine. Execute every step in sequence. Each section includes verification commands. If a step fails, diagnose before continuing; do not skip.
>
> Conventions:
> - All GitHub repos live in `~/projects`. This repo is cloned to `~/projects/dotfiles`.
> - Stow must always be run with `--dir="$HOME/projects/dotfiles" --target="$HOME"` (its default target would be `~/projects`).
> - Steps marked **sudo** need the user's password; you cannot supply it. Tell the user to run the command in their own terminal.
>
> Before changing anything:
> - Inspect the current machine state first. Check whether Homebrew, Ghostty, `gh`, and the target config files already exist.
> - Do not append Homebrew init lines to `~/.zprofile`; the repo tracks `zsh/.zprofile`, and a pre-existing file causes a stow conflict.
> - Audit the repo for machine-specific absolute paths before applying it:
>   ```bash
>   rg '/Users/' ~/projects/dotfiles --glob '!.git' --glob '!new-machine.md'
>   ```
>   Replace old home-directory paths with `$HOME`. Note: Docker Desktop appends a PATH line to `~/.zprofile` (a symlink into this repo) on first install; keep it using `$HOME`.
> - Prefer idempotent, non-interactive commands. Avoid installer scripts that rewrite shell startup files when a plain `git clone` will do.

---

## Prerequisites

- macOS 13+ (Ventura or later), Apple Silicon preferred
- Internet connection
- Apple ID signed in if App Store apps are needed
- This guide assumes a fresh or near-fresh user account

---

## Step 1 - Xcode Command Line Tools

```bash
xcode-select --install
```

Verify:

```bash
xcode-select -p
# Expected: /Library/Developer/CommandLineTools
```

---

## Step 2 - Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
```

Do **not** append the shellenv line to `~/.zprofile`.

Verify:

```bash
brew --version
```

---

## Step 3 - Clone dotfiles repo

```bash
mkdir -p ~/projects
git clone https://github.com/theothermartian/dotfiles ~/projects/dotfiles
cd ~/projects/dotfiles
```

---

## Step 4 - Install packages from Brewfile

If Ghostty.app is already installed manually, adopt it first (**sudo**, user runs it):

```bash
brew install --cask --adopt ghostty
```

Then:

```bash
brew bundle --file=~/projects/dotfiles/Brewfile
```

If `ghostty` fails because the app already exists and you can't sudo, skip it:

```bash
HOMEBREW_BUNDLE_CASK_SKIP="ghostty" brew bundle --file=~/projects/dotfiles/Brewfile
```

`docker-desktop` needs sudo. If it fails, the user runs this in their own terminal:

```bash
sudo mkdir -p /usr/local/cli-plugins && sudo chown "$USER":admin /usr/local/cli-plugins
brew install --cask docker-desktop
```

Open Docker once from `/Applications` to finish first-run setup.

Verify:

```bash
tmux -V; fzf --version; eza --version; tldr --version
```

---

## Step 5 - Install Oh My Zsh

```bash
git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
```

---

## Step 6 - Install zsh plugins

```bash
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
mkdir -p "$ZSH_CUSTOM/plugins"
git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
git clone https://github.com/marlonrichert/zsh-autocomplete "$ZSH_CUSTOM/plugins/zsh-autocomplete"
```

---

## Step 7 - Apply dotfiles with GNU stow

Back up and remove any existing targets (a pre-existing `~/.zprofile` is the usual conflict):

```bash
[ -f ~/.zprofile ] && mv ~/.zprofile ~/.zprofile.bak
```

Dry run first:

```bash
stow -nv --dir="$HOME/projects/dotfiles" --target="$HOME" zsh github ghostty ohmyposh micro yazi zed tmux
```

If clean, apply:

```bash
stow --dir="$HOME/projects/dotfiles" --target="$HOME" zsh github ghostty ohmyposh micro yazi zed tmux
```

Verify:

```bash
ls -la ~/.zshrc ~/.zprofile ~/.gitconfig ~/.tmux.conf ~/.config/ghostty ~/.config/yazi
```

---

## Step 8 - Sync Yazi plugins

Plugins (`full-border`, `smart-enter`) are committed under `yazi/.config/yazi/plugins/`. Re-sync against `package.toml`:

```bash
ya pkg install
```

> Previewer/fetcher rules belong in `yazi.toml` under `[plugin]`, not in `package.toml`.

---

## Step 9 - Reload shell

```bash
exec zsh -l
```

Expect `fastfetch` on launch, the Oh My Posh prompt, and aliases `ll`, `ld`, `lf`, `mi`, `srch`. Garbled glyphs mean the terminal font isn't JetBrains Mono (Ghostty is preconfigured).

---

## Step 10 - tmux plugins (TPM)

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/bin/install_plugins
```

Expected in `~/.tmux/plugins`: `tmux  tpm`.

---

## Step 11 - npm globals

```bash
npm install -g @anthropic-ai/claude-code   # skip if Claude Code is already installed
npm install -g notebooklm-mcp
```

---

## Step 12 - Python tools

Homebrew Python is externally managed (PEP 668); use `uv`:

```bash
uv tool install notebooklm-mcp-cli
uv tool update-shell   # puts ~/.local/bin on PATH
```

---

## Step 13 - macOS settings

```bash
bash ~/projects/dotfiles/macos.sh
```

Sets the Dock to auto-hide with no delay and no animation.

---

## Step 14 - Manual steps (need the user)

1. **SSH key**
   ```bash
   ssh-keygen -t ed25519 -C "sayak1111@gmail.com"
   ```
   Add `~/.ssh/id_ed25519.pub` to GitHub.
2. **GitHub CLI auth**: `gh auth login`
3. **Ghostty as primary terminal**: open it manually and use it as the main terminal.
4. **Rust/Cargo** if needed:
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   ```

---

## Verification Checklist

```bash
echo $SHELL; echo $ZSH
which fzf eza bat fd rg yazi micro tmux oh-my-posh zoxide fastfetch tldr docker
ls -la ~/.zshrc ~/.zprofile ~/.gitconfig ~/.tmux.conf ~/.config/ghostty ~/.config/yazi ~/.config/ohmyposh
oh-my-posh --version
type ll ld lf srch mi
ls ~/.config/yazi/plugins
test -d /Applications/Docker.app && echo "Docker OK"
defaults read com.apple.dock autohide-delay   # expect 0
```

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `stow: existing target` | Move the conflicting file aside (e.g. `~/.zprofile`), re-run `stow` |
| stow links into `~/projects` | Missing `--dir`/`--target`; always pass both |
| Prompt shows `?` boxes | Set terminal font to JetBrains Mono Nerd Font |
| `brew bundle` fails on `docker-desktop` or `ghostty` | Needs sudo; see Step 4 |
| tmux theme missing | Run `~/.tmux/plugins/tpm/bin/install_plugins` |
| `zsh-autocomplete` slows shell | Remove it from `plugins=(...)` in `.zshrc` |
| Oh My Posh theme not found | Verify `~/.config/ohmyposh/cat.json` symlink exists |
| Yazi plugins missing | Re-run `ya pkg install` |
