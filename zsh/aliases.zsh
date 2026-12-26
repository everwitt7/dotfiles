alias l='ls -lh --color=auto' ll=l la='ls -lah --color=auto'
alias ..='cd ..' ...='cd ../..' ....='cd ../../..' .....='cd ../../../..'
alias ......='cd ../../../../..' .......='cd ../../../../../..'
alias home='cd ~' docs='cd ~/Documents' down='cd ~/Downloads'
alias bin='cd ~/bin' conf='cd ~/.config' dots='cd "$_mac_dotfiles"'
alias md=mkdir rmd=rmdir
alias src='exec zsh -l'

if (( $+commands[nvim] )); then alias vim=nvim v=nvim; fi
if (( $+commands[zed] )); then alias code=zed cursor=zed; fi
if (( $+commands[hx] )); then alias x=hx; fi
if (( $+commands[herdr] )); then alias hd=herdr; fi
if (( $+commands[lazygit] )); then alias lg=lazygit; fi
if (( $+commands[zoxide] )); then alias z=zoxide; fi
if (( $+commands[claude] )); then alias c=claude; fi

alias python=python3 pip=pip3
alias vinit='python3 -m venv venv' vact='source venv/bin/activate'
alias pipup='python3 -m pip install --upgrade pip' jl='jupyter lab'

# Frequently used Git shortcuts, independent of a shell framework.
alias g=git ga='git add' gb='git branch' gco='git checkout' gsw='git switch'
alias gst='git status' gss='git status --short' gd='git diff' gdca='git diff --cached'
alias gl='git pull' gp='git push' grb='git rebase'
alias gc='git commit --verbose' gca='git commit --verbose --all' gcmsg='git commit -m'
alias glog='git log --oneline --decorate --graph' glg='git log --stat'
