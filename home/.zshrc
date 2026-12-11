eval "$(/opt/homebrew/bin/brew shellenv)"

# Completion (brew shellenv already added Homebrew's completions to fpath)
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt extended_history share_history hist_ignore_all_dups hist_ignore_space

# Up/down arrows search history by what's already typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

setopt auto_cd
export CLICOLOR=1

eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
eval "$(mise activate zsh)"
eval "$(fzf --zsh)"
command -v wt >/dev/null && eval "$(command wt config shell init zsh)"
# eval "$(pyenv init -)"

export PATH=${PATH}:${HOME}/bin;
export PATH=${PATH}:${HOME}/.local/bin;

export PNPM_HOME="$HOME/Library/pnpm"

export PATH=${PATH}:${PNPM_HOME};

export EDITOR='nvim'

export HOMEBREW_NO_ANALYTICS=1

export ANTHROPIC_API_KEY="$(security find-generic-password -s ANTHROPIC_API_KEY -a "$USER" -w 2>/dev/null)"

export LANG=en_US.UTF-8;
export LC_ALL=en_US.UTF-8;

alias update='source ~/bin/update'
alias cleanup='source ~/bin/cleanup'
alias vim='nvim'
alias cat='bat'
alias d='cd ~/Developer'
alias g='git'
alias h='history'
alias l='ls -la'
alias ip='dig +short myip.opendns.com @resolver1.opendns.com'
alias localip='ipconfig getifaddr en0'
alias dig='dig +nostats +nocomments +nocmd'
alias grep="grep --color=auto"
alias show='defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder'
alias hide='defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder'
alias week='date +%V'
alias simulator='open /Applications/Xcode.app/Contents/Developer/Applications/Simulator.app'
alias chromekill='ps ux | grep "[C]hrome Helper --type=renderer" | grep -v extension-process | tr -s " " | cut -d " " -f2 | xargs kill'

function c() {
  if [ $# -eq 0 ]; then
    code .;
  else
    code "$@";
  fi
}

function o() {
  if [ $# -eq 0 ]; then
    open .;
  else
    open "$@";
  fi
}

function token() {
  openssl rand -base64 40 | sed 's/[^a-zA-Z0-9]//g' | cut -c1-48 | pbcopy
}

# Per-machine settings and secrets; untracked.
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
