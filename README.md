# dotfiles

My terminal setup for macOS and Linux ([Omarchy](https://omarchy.org)), themed with [Catppuccin Mocha](https://catppuccin.com) and managed with [GNU Stow](https://www.gnu.org/software/stow/).

Most packages work on both. `brew`, `karabiner` and `fish/mac.fish` are for the Mac only.

## What's inside

| Package | Config for | Highlights |
|---|---|---|
| [`fish`](fish/.config/fish/config.fish) | [fish](https://fishshell.com) | `fzf`, `zoxide`, `mise` and `lsr`, plus a Mac-only [`mac.fish`](fish/mac.fish) |
| [`starship`](starship/.config/starship.toml) | [Starship](https://starship.rs) | Custom prompt |
| [`ghostty`](ghostty/.config/ghostty/config.ghostty) | [Ghostty](https://ghostty.org) | Hack Nerd Font, Catppuccin Mocha and tabs in the title bar |
| [`tmux`](tmux/.config/tmux/tmux.conf) | [tmux](https://github.com/tmux/tmux) | Rounded status bar, per-program window icons and a colored session list |
| [`rex`](rex/.config/rex/init.lua) | [Rex](https://www.superlogical.com/rex) | Keybindings migrated from tmux (`Ctrl-s` prefix) |
| [`nvim`](nvim/.config/nvim/init.lua) | [Neovim](https://neovim.io) | [lazy.nvim](https://github.com/folke/lazy.nvim), LSP, completion, Treesitter, Neo-tree and Yazi |
| [`zed`](zed/.config/zed/settings.json) | [Zed](https://zed.dev) | Settings, keymap and tasks |
| [`karabiner`](karabiner/.config/karabiner/karabiner.json) | [Karabiner-Elements](https://karabiner-elements.pqrs.org) | Mac only. Caps Lock is Esc when tapped and Control when held |
| [`brew`](brew/Brewfile) | [Homebrew](https://brew.sh) | Mac only. The tools I install on a new Mac |

## Install

> [!WARNING]
> These are my personal settings, and the Brewfile installs everything in it, including tools you may not want. Read through them first and keep what you like.

The steps are written for the Mac and assume [Homebrew](https://brew.sh) is already installed. On Linux, install the same tools with your package manager, skip step 2, and skip the Mac-only parts of step 4.

**1. Clone the repo**

```bash
git clone https://github.com/alisayed95/dotfiles.git ~/dotfiles
```

**2. Install the tools**

Review the [Brewfile](brew/Brewfile) first, then run:

```bash
brew bundle --file=~/dotfiles/brew/Brewfile
```

Ghostty, Zed and Karabiner-Elements aren't in the Brewfile. Install the ones you want separately.

**3. Install lsr**

fish runs [`lsr`](https://github.com/alisayed95/lsr) for `ls`. It's my own Rust replacement for `colorls`. Cargo comes with the Brewfile's `rust`:

```bash
cargo install --git https://github.com/alisayed95/lsr
```

**4. Link the configs**

Stow refuses to overwrite existing files, so move any config you already have out of the way first. Link only the packages you want:

```bash
stow -d ~/dotfiles -t ~ starship ghostty rex nvim zed karabiner
```

For fish, create `~/.config/fish` first. Stow then links `functions/` and `config/` as whole folders, so adding or removing a file in the repo takes effect right away, while the files fish writes for itself stay out of this repo:

```bash
mkdir -p ~/.config/fish && stow -d ~/dotfiles -t ~ fish
```

Use `--no-folding` for tmux, so plugins install in `~/.config/tmux/plugins` and not inside this repo:

```bash
stow -d ~/dotfiles -t ~ --no-folding tmux
```

On the Mac, also link `mac.fish`, which adds Homebrew and the prompt:

```bash
mkdir -p ~/.config/fish/conf.d && ln -s ~/dotfiles/fish/mac.fish ~/.config/fish/conf.d/mac.fish
```

Then make fish your login shell, and reopen your terminal:

```bash
echo /opt/homebrew/bin/fish | sudo tee -a /etc/shells && chsh -s /opt/homebrew/bin/fish
```

On Linux, fish is usually in `/etc/shells` already, so `chsh -s /usr/bin/fish` is enough.

**5. Install the tmux plugins**

```bash
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
```

Then start tmux and press `Ctrl-s` followed by `I`.

## tmux keys

The prefix is `Ctrl-s`.

| Keys | Action |
|---|---|
| `prefix` + `r` | Reload the config |
| `prefix` + `s` | Open the session list |
| `prefix` + `h` / `j` / `k` | Move between panes |

## Private settings

fish also loads any file in `~/.config/fish/conf.d`, such as `conf.d/local.fish`. That file isn't in this repo, so it's the place for tokens and machine-specific settings:

```fish
set -gx MY_TOKEN "..."
```

## Using it

The files in your home folder are symlinks into this repo, so edit them as usual and commit from `~/dotfiles`. To remove a package's links:

```bash
stow -d ~/dotfiles -t ~ -D ghostty
```
