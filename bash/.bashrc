[[ $- == *i* ]] || return

# Save each command and pick up history from other terminals.
HISTCONTROL=ignoreboth
HISTIGNORE='&:[bf]g:c:clear:history:exit:q:pwd:* --help'
shopt -s histappend cdspell
PROMPT_COMMAND+=('history -a; history -n')

if command -v tput >/dev/null; then
  export LESS_TERMCAP_md="$(tput bold 2>/dev/null; tput setaf 2 2>/dev/null)"
  export LESS_TERMCAP_me="$(tput sgr0 2>/dev/null)"
fi

export FZF_BASE=/usr/share/fzf
for script in "$HOME"/.private/*; do
  [[ -f $script && $script != *.zsh ]] && source "$script"
done
unset script

if ! declare -F _init_completion >/dev/null && [[ -r /usr/share/bash-completion/bash_completion ]]; then
  source /usr/share/bash-completion/bash_completion
fi
if [[ -r /usr/share/doc/pkgfile/command-not-found.bash ]]; then
  source /usr/share/doc/pkgfile/command-not-found.bash
fi

bind '"\e[1;5C": forward-word'
bind '"\e[1;5D": backward-word'
bind '"\C-h": backward-kill-word'
bind '"\e[3~": delete-char'
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'

alias grep='grep --color=auto'
alias ls='ls --color=auto'
command -v eza >/dev/null && alias ls='eza -lh --group-directories-first --icons=auto'
alias hx='helix'
alias fx='felix'
alias jctl='journalctl -p 3 -xb'
alias aur='pacman -Qm'

cleanup() {
  local -a orphans
  mapfile -t orphans < <(pacman -Qtdq)
  if (( ${#orphans[@]} )); then
    sudo pacman -Rsn "${orphans[@]}"
  fi
}

alias rs='source ~/.local/bin/pmenu resume'
alias pk='source ~/.local/bin/pmenu kill'

export PATH="$PATH:$HOME/scripts/"

export EDITOR="helix"

# ------
# PROMPT
# ------
PS1='\[\e[32m\]\u\[\e[0m\] \w'
if command -v go-git-prompt >/dev/null; then
  PS1+=' $(go-git-prompt prompt)'
fi
PS1+='\n\$ '

# ----
# FLIP
# ----
export GHOSTTY_CONFIG=$HOME/.config/ghostty/config
export GHOSTTY_DARK="amber"
export GHOSTTY_LIGHT="rocketpop"
export HELIX_CONFIG=$HOME/.config/helix/config.toml
export HELIX_DARK="amber"
export HELIX_LIGHT="rocketpop"

# ----------------------
# LANGUAGE ENV VARIABLES
# ----------------------
# Go
export PATH="$PATH:$HOME/go/bin/"
export CGO_ENABLED=1

# NVM
nvm_file="/usr/share/nvm/init-nvm.sh"
[[ -f $nvm_file ]] && source $nvm_file

# Cargo
cargo_file="$HOME/.cargo/env"
[[ -f $cargo_file ]] && source $cargo_file
export PATH="$PATH:$HOME/.cargo/bin"

# Dotnet
export PATH="$PATH:$HOME/.dotnet/tools"

# GHCup
export PATH="$HOME/.ghcup/bin:$HOME/.cabal/bin:$PATH"

# Local Bin
export PATH="$HOME/.local/bin:$PATH"
