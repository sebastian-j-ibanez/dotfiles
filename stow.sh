#! /usr/bin/bash

if [[ -e ~/.bashrc && ! -L ~/.bashrc ]]; then
  mv --backup=numbered ~/.bashrc ~/.bashrc.bak || exit 1
fi
stow -t ~ bash || exit 1
stow -t ~ ghostty git helix
