#!/bin/bash

# Sets Neovim as the editor for visudo, without asking. It may come from the
# package (/usr/bin) or be installed by hand (/usr/local/bin), which
# update-alternatives has to be told about first
if nvim=$(PATH=/usr/local/bin:/usr/bin command -v nvim); then
  sudo update-alternatives --install /usr/bin/editor editor "$nvim" 30 &&
    sudo update-alternatives --set editor "$nvim"
else
  echo 'Neovim is not installed, leaving the editor as it is'
fi

# Lets VirtualBox pass USB devices through to VMs (effective after the next login)
sudo usermod -aG vboxusers "$USER"

# Chinese input with Pinyin, next to the German layout. Switch between the two
# with Super+Space (takes effect after the next login)
sudo apt --yes install ibus-libpinyin fonts-noto-cjk &&
  gsettings set org.cinnamon.desktop.input-sources sources "[('xkb', 'de+deadtilde'), ('ibus', 'libpinyin')]"

"$(dirname "$0")"/keyboard.sh
"$(dirname "$0")"/hp_keyboard_patches.sh
