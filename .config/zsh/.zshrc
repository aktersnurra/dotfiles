# zsh config. Login environment lives in ~/.config/shell/profile.

setopt autocd extendedglob nomatch menucomplete interactive_comments
unsetopt beep
stty stop undef # Disable ctrl-s to freeze terminal.
zle_highlight=('paste:none')

# History in cache directory:
HISTSIZE=100000
SAVEHIST=100000
HISTFILE="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/history"
setopt inc_append_history share_history hist_ignore_space hist_ignore_dups \
	hist_save_no_dups hist_find_no_dups

# Load aliases and shortcuts if existent.
for rc in shortcutrc shortcutenvrc aliasrc zshnameddirrc; do
	[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/shell/$rc" ] && source "${XDG_CONFIG_HOME:-$HOME/.config}/shell/$rc"
done; unset rc

# Basic auto/tab complete:
autoload -U compinit bashcompinit
zstyle ':completion:*' menu select
zmodload zsh/complist
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$ZSH_VERSION"
bashcompinit
_comp_options+=(globdots) # Include hidden files.

# vi mode
bindkey -v
export KEYTIMEOUT=1

# Use vim keys in tab complete menu:
bindkey -M menuselect '^h' vi-backward-char
bindkey -M menuselect '^k' vi-up-line-or-history
bindkey -M menuselect '^l' vi-forward-char
bindkey -M menuselect '^j' vi-down-line-or-history
bindkey -v '^?' backward-delete-char

# Change cursor shape for different vi modes.
zle-keymap-select() {
	case $KEYMAP in
		vicmd) echo -ne '\e[1 q' ;;      # block
		viins | main) echo -ne '\e[5 q' ;; # beam
	esac
}
zle -N zle-keymap-select
zle-line-init() {
	zle -K viins
	echo -ne '\e[5 q'
}
zle -N zle-line-init
echo -ne '\e[5 q'                # Use beam shape cursor on startup.
preexec() { echo -ne '\e[5 q'; } # Use beam shape cursor for each new prompt.

# Use lf to switch directories and bind it to ctrl-o
lfcd() {
	tmp="$(mktemp -uq)"
	trap 'rm -f $tmp >/dev/null 2>&1 && trap - HUP INT QUIT TERM PWR EXIT' HUP INT QUIT TERM PWR EXIT
	lf -last-dir-path="$tmp" "$@"
	if [ -f "$tmp" ]; then
		dir="$(cat "$tmp")"
		[ -d "$dir" ] && [ "$dir" != "$(pwd)" ] && cd "$dir"
	fi
}
bindkey -s '^o' '^ulfcd\n'
bindkey -s '^a' '^ubc -lq\n'
bindkey -s '^f' '^ucd "$(dirname "$(fzf)")"\n'
bindkey '^[[P' delete-char

# Prefix history search with the arrow keys.
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward

# Edit line in vim with ctrl-e:
autoload edit-command-line
zle -N edit-command-line
bindkey '^e' edit-command-line
bindkey -M vicmd '^[[P' vi-delete-char
bindkey -M vicmd '^e' edit-command-line
bindkey -M visual '^[[P' vi-delete

source "$ZDOTDIR/prompt"

export GPG_TTY="$(tty)"

# Toolchains: mise for node and per-project pins, opam for OCaml.
command -v mise >/dev/null && eval "$(mise activate zsh)"
[ -r "$OPAMROOT/opam-init/init.zsh" ] && source "$OPAMROOT/opam-init/init.zsh" >/dev/null 2>&1

# fzf: ctrl-r history, ctrl-t files, alt-c cd. Bound after vi mode, which
# resets the keymaps.
command -v fzf >/dev/null && source <(fzf --zsh)
bindkey 'ç' fzf-cd-widget

# zoxide replaces cd; it must load after everything that defines cd hooks.
command -v zoxide >/dev/null && eval "$(zoxide init zsh --cmd cd)"

# Plugins from pacman. Syntax highlighting must be last.
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
	[ -f "/usr/share/zsh/plugins/$plugin/$plugin.zsh" ] && source "/usr/share/zsh/plugins/$plugin/$plugin.zsh"
done; unset plugin
