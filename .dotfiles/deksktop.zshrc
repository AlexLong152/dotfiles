# zmodload zsh/zprof    
export EDITOR="nvim"
export LD_LIBRARY_PATH=/usr/local/hdf5/openmpi/lib:$LD_LIBRARY_PATH
export CLAUDE_CODE_MAX_OUTPUT_TOKENS=128000
export PATH=/usr/local/hdf5/openmpi/bin:$PATH
# export PATH=$HOME/.local/curl-8.13.0/bin:$PATH
ZSH_THEME="simple"
NEWLINE=$'\n'
PROMPT="%{%B%F{white}%}%(!.Λ.λ) %{%B%F{cyan}%}%~ %(!.%{%B%F{green}%}>%{%B%F{cyan}%}>%{%B%F{green}%}>.%{%B%F{cyan}%}>%{%B%F{magenta}%}>%{%B%F{cyan}%}>)%f%b"
PROMPT="%{%B%F{white}%}%(!.Λ.ξ) %{%B%F{cyan}%}%~ %(!.%{%B%F{green}%}>%{%B%F{cyan}%}>%{%B%F{green}%}>.%{%B%F{cyan}%}>%{%B%F{magenta}%}>%{%B%F{cyan}%}>)%f%b"
setopt histignorealldups sharehistory
#My stuff
#alias grep="grep -n"
alias nv="nvim"
#alias vim="nvim"
alias v="nvim"
alias p="~/env/bin/python3"
# alias python="~/env/bin/python3"
alias ipython="source ~/env/bin/activate; ipython -c 'import numpy as np; from matplotlib import pyplot as plt' -i"
alias sync="onedrive --sync"
alias den="cd ~/OneDrive/DENSITIES"
alias lisresult="cd /home/alexander/Dropbox/COMPTON-RESULTS-FROM-DENSITIES/results-6Li/" 
alias lisres="cd /home/alexander/Dropbox/COMPTON-RESULTS-FROM-DENSITIES/results-6Li/" 
alias piphoto="cd /home/alexander/Dropbox/PionPhotoProduction/"
alias drop="cd /home/alexander/Dropbox/"
alias pion="cd /home/alexander/Dropbox/PionPion/"
alias photo="cd /home/alexander/Dropbox/PionPhotoProduction/"
alias dens="cd ~/OneDrive/DENSITIES"
alias one="cd /home/alexander/OneDrive/DensityScattering/PionPhotoProdThresh.onebody"
alias two="cd /home/alexander/OneDrive/DensityScattering/PionPhotoProdThresh.twobody"
alias tools="cd /home/alexander/OneDrive/DensityScattering/tools"
alias compton="cd /home/alexander/OneDrive/DensityScattering/tools/Compton"

alias ds="cd ~/OneDrive/DensityScattering/"
alias main="cd ~/OneDrive/main/"

alias c="cd ~/.config"
alias m="cd ~/OneDrive/ml"
alias i="nvim ~/.config/nvim/"
alias o='cd ~/OneDrive'

alias getfile='python3 /home/alexander/OneDrive/DensityScattering/tools/get_file.py'
alias getFile='python3 /home/alexander/OneDrive/DensityScattering/tools/get_file.py'
alias GetFile='python3 /home/alexander/OneDrive/DensityScattering/tools/get_file.py'

alias senv='source ~/env/bin/activate'
# cploc() {readlink -f $1 |wl-copy}
cploc() {
  readlink -f "$1" | xclip -selection clipboard
}
alias ccc="xclip -sel clip"
alias clip="xclip -sel clip"
# paste() {
#   xclip -selection clipboard -t image/png -o > "$1"
# }
paste() {
  local mime
  mime=$(xclip -selection clipboard -o -t TARGETS 2>/dev/null | grep -m1 'image/png')
  if [[ -n "$mime" ]]; then
    xclip -selection clipboard -t image/png -o > "$1"
  else
    xclip -selection clipboard -o > "$1"
  fi
}
# Filter out certain file types when ls is called without arguments
ls() {
  if [[ $# -eq 0 ]]; then
    # No arguments - filter out unwanted file types
    command ls --color=auto --group-directories-first\
     --hide='*.synctex.gz'\
     --hide='*.toc'\
     --hide='*.o'\
     --hide='*.run.xml'\
     --hide='*.bbl'\
     --hide='*.bcf'\
     --hide='*.fdb_latexmk'\
     --hide='*.aux'\
     --hide='*.blg'\
     --hide='*.fls'\
     --hide='Dis-AlexanderLong.log'\
     --hide='Dis-AlexanderLong.out'
  else
    # Arguments provided (like -a) - show everything
    command ls --color=auto --group-directories-first "$@"
  fi
}

# remove any leftover cd–alias
unalias cd 2>/dev/null

# override cd, but use the real builtin
cd() {
  builtin cd "$@"    || return   # ← call the real cd, not the function
  ls                           # ← now your ls alias will list the new dir
}
# PATH variable delaration
export PATH="/usr/local/bin:$PATH"
export PATH="/usr/local:$PATH"
# export PATH="$HOME/spack/bin:$PATH"
export PATH="/usr/include:$PATH"
export PATH="/home/alexander/.local/bin:$PATH"
export PYTHONPATH=""

# run a process, but detach it from the terminal so you can close the terminal without killing the process
# and redirect all output to /dev/null so you don't get any output in the terminal
de() {
  nohup "$@" &>/dev/null &
}

detach() {
  nohup "$@" &>/dev/null &
}
#latex install
#MANPATH=/home/along/texlive/2021/texmf-dist/doc/man:$MANPATH; export MANPATH
#INFOPATH=/home/along/texlive/2021/texmf-dist/doc/info:$INFOPATH; export INFOPATH

bindkey -v	#vim keybindings
# Keep 1000 lines of history within the shell and save it to ~/.zsh_history:
HISTSIZE=1000
SAVEHIST=1000
HISTFILE=~/.zsh_history

# Use modern completion system
autoload -Uz compinit
compinit
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete _correct _approximate
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' menu select=2
eval "$(dircolors -b)"
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' list-colors ''
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list '' 'm:{a-z}={A-Z}' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=* l:|=*'
zstyle ':completion:*' menu select=long
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true

zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'



# Created by `pipx` on 2024-10-24 17:15:20
export PATH=~/.npm-global/bin:$PATH
export PATH=~/.npm-global/bin:$PATH
export PATH="$HOME/.nvm/versions/node/v22.19.0/bin:$PATH"
export PATH="$HOME/.ruff.toml:$PATH"
# export NVM_DIR="$HOME/.nvm"
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
# [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
# zprof
eval "$(direnv hook zsh)"
eval "$(direnv hook zsh)"
