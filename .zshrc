source ~/.bashrc
# zsh built in vi mode
# bindkey -v
# view git branch on prompt
# Enable substitution in the prompt.
setopt prompt_subst

# Config for prompt. PS1 synonym.
if [ -n "$SSH_CLIENT" ]; then
    prompt='%F{cyan}%n@%m %~ $(git_branch_name) # '
else
    prompt='%n@%m %~ $(git_branch_name) # '
fi

# loading antigen
source ~/antigen.zsh

# load oh-my-zsh
antigen use oh-my-zsh

# improved vi mode
# zsh-vi-mode resets keybindings when it initializes, which would wipe fzf's
# Ctrl-R / Ctrl-T / Alt-C widgets, so load fzf's bindings after it instead.
zvm_after_init_commands+=('command -v fzf >/dev/null && source <(fzf --zsh)')
antigen bundle jeffreytse/zsh-vi-mode
antigen bundle git

#antigen theme robbyrussell

# tell antigen that I'm done
antigen apply

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

export EDITOR="vim"

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'vv' edit-command-line


. "$HOME/.local/bin/env"

# fzf: reuse rg-based FZF_DEFAULT_COMMAND (from .exports) for Ctrl-T
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# zoxide: `z <partial>` to jump, `zi` for fzf picker. Keep at end of file.
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
