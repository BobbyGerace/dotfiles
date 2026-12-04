# local settings
if [ -f ~/.zshrc_local ]; then
    source ~/.zshrc_local
fi

# shared configuration
if [ -f ~/.commonrc ]; then
    source ~/.commonrc
fi

bindkey "^[[1;3C" forward-word
bindkey "^[[1;3D" backward-word

# ---------------------------------------------------------------------------
# History. Apple's /etc/zshrc sets HISTFILE/HISTSIZE/SAVEHIST first and caps
# on-disk history at 1000 lines; /etc/zshrc runs before this file, so these
# assignments win. Goal: up-arrow still works after a reboot.
# ---------------------------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=200000              # entries kept in memory
SAVEHIST=200000              # entries kept on disk (was 1000)

setopt INC_APPEND_HISTORY    # write each command as it runs, not at shell exit
setopt EXTENDED_HISTORY      # record timestamp + duration per entry
setopt HIST_IGNORE_DUPS      # skip an immediately repeated command
setopt HIST_IGNORE_SPACE     # a leading space keeps a command out of history
setopt HIST_REDUCE_BLANKS    # normalise whitespace before saving
setopt HIST_VERIFY           # expand !! onto the line instead of running it blind
# Not set: SHARE_HISTORY. It would interleave all panes into one timeline, so
# up-arrow in a worktree pane would surface commands from unrelated panes.

setopt PROMPT_SUBST  # Allows for command substitution in the prompt
# Check if in an SSH session, and if so, prepend hostname
local ssh_prefix=""
if [[ -n $SSH_CLIENT ]]; then
    ssh_prefix="%F{cyan}%m %f"
fi

PROMPT='
'$ssh_prefix'%F{blue}%~%F{magenta}$(__git_ps1 " %s") %F{8}%*
%(?.%F{green}.%F{red})λ%f '

# Some other nice prompt characters:  ➜ λ

. "$HOME/.local/bin/env"
export PATH="$HOME/.local/bin:$PATH"
export DOTNET_ROOT=/usr/local/share/dotnet

# bun completions
[ -s "/Users/robert/.bun/_bun" ] && source "/Users/robert/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export PATH="$PATH:/usr/local/share/dotnet"

eval "$(fnm env --use-on-cd)"

# Pi
export PATH="/Users/robert/.local/share/fnm/node-versions/v24.15.0/installation/bin:$PATH"
