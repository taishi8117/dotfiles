#!/bin/bash

PLUGIN_DIR=$(zsh -fc 'source ~/.zshenv; print -r -- $ZSH_PLUGIN_DIR')
rm -rf ~/.zshrc ~/.zshenv "$PLUGIN_DIR"

