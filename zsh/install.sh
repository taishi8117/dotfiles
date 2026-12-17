#!/bin/bash
# Install or update the zsh setup. Safe to rerun: links are refreshed and
# plugins already cloned are updated with a fast-forward pull.
set -eu

DOTFILES_ROOT=$(git rev-parse --show-toplevel)

ZSHRC=$HOME/.zshrc
ZSHENV=$HOME/.zshenv

ln -sfn $DOTFILES_ROOT/zsh/zshrc $ZSHRC
ln -sfn $DOTFILES_ROOT/zsh/zshenv $ZSHENV

# Plugin directory comes from zshenv, the one place it is defined.
PLUGIN_DIR=$(zsh -fc 'source "$1"; print -r -- $ZSH_PLUGIN_DIR' zsh "$DOTFILES_ROOT/zsh/zshenv")
mkdir -p "$PLUGIN_DIR"

# Plugins sourced by zshrc section 1.
for repo in \
    https://github.com/ohmyzsh/ohmyzsh \
    https://github.com/zsh-users/zsh-autosuggestions \
    https://github.com/zsh-users/zsh-syntax-highlighting \
    https://github.com/djui/alias-tips; do
  dir="$PLUGIN_DIR/$(basename "$repo")"
  if [ -d "$dir/.git" ]; then
    git -C "$dir" pull -q --ff-only
  else
    git clone -q --depth 1 "$repo" "$dir"
  fi
done

# Adding https://gist.github.com/jessesquires/d0f3fc99be8208394a450ce86443ce7d
git config --global alias.smartlog "log --graph --pretty=format:'commit: %C(bold red)%h%Creset %C(red)<%H>%Creset %C(bold magenta)%d %Creset%ndate: %C(bold yellow)%cd %Creset%C(yellow)%cr%Creset%nauthor: %C(bold blue)%an%Creset %C(blue)<%ae>%Creset%n%C(cyan)%s%n%Creset'"

git config --global alias.sl '!git smartlog'

# Here, ~/.zshenv and ~/.zshrc are loaded
zsh -ic "echo 'hello dotfiles: zsh'"
