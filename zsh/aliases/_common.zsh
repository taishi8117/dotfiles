############################## Alias Settings ##################################

alias rg='rg -p'
alias less='less -RFX'
alias grep='grep --color=auto'
alias -g JL='| jq -C . | less -RFX'
alias -g L='| less'
alias -g H='| head'
alias -g G='| grep'
alias -g GI='| grep -ri'
alias -g D='doppler run --'

# エイリアス
if [ "$(uname)" = 'Darwin' ]; then
    # Do something under Mac OS X platform        
    # echo "Using Darwin"
    export CLICOLOR=1
    export LSCOLORS=GxFxCxDxBxegedabagaced
    alias ls='ls -G'
    alias lst='ls -ltr'
    alias l='ls -ltr'
    alias la='ls -la'
    alias ll='ls -l'
    chpwd() { ls -ltr -G } # cdの後にlsを実行
elif [ "$(expr substr $(uname -s) 1 5)" = 'Linux' ];  then
    # Do something under GNU/Linux platform
    # echo "Using Linux"
    alias ls='ls --color=auto'
    alias l='ls -alhtr'
    alias la='ls -la'
    alias ll='ls -l'
    chpwd() { ls -ltr --color=auto } # cdの後にlsを実行
fi

alias so='source'
alias vim='nvim'
alias v='vim'
alias vi='vim'
alias vz='vim ~/.zshrc'
alias c='cdr'
alias h='fc -lt '%F %T' 1' # historyに日付を表示
alias mkdir='mkdir -p'
alias ..='c ../'
alias back='pushd'
alias diff='diff -U1'

# change the current directory to the parent directory that contains the .git folder
alias groot='cd "`git rev-parse --show-toplevel`"'

# tmux
alias t='tmux'
alias ta='t attach -t'


function cl () {
  ccat $1 | less
}

# open PATH|URL...: like macOS open, in the default app (folders in the file
# manager); no argument opens the current folder. Returns at once.
if (( $+commands[gio] )) && [[ $OSTYPE != darwin* ]]; then
  open() { gio open "${@:-.}" }
fi
