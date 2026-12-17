alias ssh-password-only='ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no'


function wut() {
  curl --silent cheat.sh/$1 | less
}

function feat() {
    dirname=${PWD##*/}
    git add . && git commit -m "feat(${dirname}): $1"
}


function chore() {
    dirname=${PWD##*/}
    git add . && git commit -m "chore(${dirname}): $1"
}

function fix() {
    dirname=${PWD##*/}
    git add . && git commit -m "fix(${dirname}): $1"
}

alias grh='git reset HEAD~'
alias gsl='git sl'

alias vimplug='vim ~/dotfiles/vim/rc/dein.toml'
alias lg=lazygit
