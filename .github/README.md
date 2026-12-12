# dotfiles

My Artix Linux (runit) setup: dwm, st, dmenu and dwmblocks on X11, zsh, lf,
neovim, tmux, newsboat and neomutt. Laid out after Luke Smith's
[voidrice](https://github.com/LukeSmithxyz/voidrice).

## Layout

The repo is a bare git repository at `~/dotfiles` with `$HOME` as its work
tree, so files live where programs expect them and nothing is symlinked.
Untracked files are hidden (`status.showUntrackedFiles no`).

| Path | What |
|---|---|
| `.config/shell/profile` | Login environment: PATH, default programs, XDG paths, toolchains. Starts X on tty1. `~/.zprofile` links here. |
| `.config/shell/aliasrc` | Aliases, shared by any POSIX shell. |
| `.config/shell/bm-dirs`, `bm-files` | Bookmarks, compiled by `shortcuts` into aliases (`cf`, `cfz`), variables (`$cf`), zsh named dirs (`~cf`) and lf maps (`Ccf`, `Ecfz`). |
| `.config/zsh/.zshrc`, `prompt` | Interactive zsh: vi mode, completion, history, fzf, zoxide, mise, opam. |
| `.config/x11/` | `xinitrc` (session bus, then dwm), `xprofile` (autostart), `xresources` (colors). `~/.xprofile` links here. |
| `.config/crontab` | User cron jobs. |
| `.config/mise/config.toml` | Global tools from mise. |
| `.config/packages` | Explicitly installed packages (`pacman -Qqe`). |
| `.local/bin/` | Scripts, all on PATH. `statusbar/` feeds dwmblocks, `cron/` runs from cron. |
| `.github/README.md` | This file. |

Built separately, each in its own repo under `~/.local/src`:
[dwm](https://github.com/aktersnurra/dwm),
[st](https://github.com/aktersnurra/st),
[dmenu](https://github.com/aktersnurra/dmenu),
[dwmblocks](https://github.com/aktersnurra/dwmblocks),
[slock](https://github.com/aktersnurra/slock).
Neovim's config is [aktersnurra/nvim](https://github.com/aktersnurra/nvim),
linked to `~/.config/nvim`.

## Install

```sh
# Packages (AUR ones need paru).
paru -S --needed - < <(curl -fsSL https://raw.githubusercontent.com/aktersnurra/dotfiles/master/.config/packages)

# Dotfiles into $HOME. Move aside any file the checkout reports as in the way.
git clone --bare https://github.com/aktersnurra/dotfiles.git ~/dotfiles
dots() { git --git-dir="$HOME/dotfiles" --work-tree="$HOME" "$@"; }
dots checkout
dots config status.showUntrackedFiles no

# Suckless programs.
for p in dwm st dmenu dwmblocks slock; do
	git clone "https://github.com/aktersnurra/$p.git" ~/.local/src/$p
	(cd ~/.local/src/$p && doas make install)
done

# Tools, cron jobs and shell.
mise install
crontab ~/.config/crontab
chsh -s /bin/zsh
```

Log in on tty1 and X starts.

## Day to day

- `dots status`, `dots add`, `dots commit`: the `dots` alias is git for this repo.
- `dua`: push the dotfiles to every remote.
- `ref`: rebuild shortcuts after editing `bm-dirs` or `bm-files`.
- `se`: pick a script in `~/.local/bin` and edit it.
- `pacman -Qqe > ~/.config/packages`: refresh the package list.
- `mise up`: update the tools in the global mise config.

## Keys worth knowing

| Key | Action |
|---|---|
| `ctrl-o` | lf, then cd to where you quit it |
| `ctrl-f` | fzf a file, cd to its directory |
| `ctrl-r`, `ctrl-t`, `alt-c` | fzf history, files, cd |
| `ctrl-e` | edit the command line in nvim |
| `Mod+p`, `Mod+Shift+p`, `Print` | screenshot a region, the window, the screen (saved to `~/Pictures/screenshots`, copied to the clipboard) |
