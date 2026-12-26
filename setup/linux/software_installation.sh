#!/bin/bash

packages=(
  albert
  ansible
  calibre
  chromium
  copyq
  element-desktop
  flatpak
  gimp
  git
  gitg
  github-desktop
  gnome-shell-extension-manager
  gnome-snapshot
  grub-customizer
  keepassxc
  #libmysqlclient-dev
  #mysql-client
  #mysql-server
  # mysql-workbench
  mise
  nodejs
  npm
  #pgadmin3
  #postgresql
  silversearcher-ag
  synaptic
  ttf-mscorefonts-installer
  tree
  usb-creator-gtk
  virtualbox
  #wine
  vlc
  xclip

  # ifconfig
  net-tools
  nextcloud-desktop
  ruby-full
  signal-desktop
  yt-dlp

  # Dependencies of pdf-crop-margins
  # ghostscript
  # poppler-utils
  # python3-pip
  # python3-setuptools
  # python3-tk

  # Dependencies of borg backup with mount (https://docs.borgbase.com/restore/mount/)
  python3-pyfuse3

  # for element-desktop
  apt-transport-https

  # for noevim's telescope plugin
  ripgrep

  # for neovim's luarocks plugin
  lua5.1
)

# Prereqs for adding repos
sudo apt update -y && sudo apt install -y gpg wget curl

# Add repo for Albert
albert_repo=https://download.opensuse.org/repositories/home:/manuelschneid3r/xUbuntu_26.04/
albert_keyring=/usr/share/keyrings/albert-archive-keyring.gpg
curl -fsSL ${albert_repo}Release.key | gpg --dearmor | sudo tee $albert_keyring >/dev/null
echo "deb [signed-by=$albert_keyring] $albert_repo /" | sudo tee /etc/apt/sources.list.d/home:manuelschneid3r.list
# Earlier versions of this script trusted the key for all repositories
sudo rm -f /etc/apt/trusted.gpg.d/home_manuelschneid3r.gpg

# Add repo for Github client
# wget -qO - https://apt.packages.shiftkey.dev/gpg.key | gpg --dearmor | sudo tee /usr/share/keyrings/shiftkey-packages.gpg > /dev/null
# sudo sh -c 'echo "deb [arch=amd64 signed-by=/usr/share/keyrings/shiftkey-packages.gpg] https://apt.packages.shiftkey.dev/ubuntu/ any main" > /etc/apt/sources.list.d/shiftkey-packages.list'

# Add repo Signal client
# 1. Install our official public software signing key:
wget -qO- https://updates.signal.org/desktop/apt/keys.asc | gpg --dearmor | sudo tee /usr/share/keyrings/signal-desktop-keyring.gpg >/dev/null
# 2. Add our repository to your list of repositories:
echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/signal-desktop-keyring.gpg] https://updates.signal.org/desktop/apt xenial main' |
  sudo tee /etc/apt/sources.list.d/signal-xenial.list

# Add repo for yt-dlp
sudo add-apt-repository -y ppa:tomtomtom/yt-dlp

# Add repo for grub-customizer
sudo add-apt-repository -y ppa:danielrichter2007/grub-customizer

# Add repo for element-desktop
sudo wget -O /usr/share/keyrings/element-io-archive-keyring.gpg https://packages.element.io/debian/element-io-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/element-io-archive-keyring.gpg] https://packages.element.io/debian/ default main" | sudo tee /etc/apt/sources.list.d/element-io.list

# Add repo for mise
sudo install -dm 755 /etc/apt/keyrings
wget -qO - https://mise.jdx.dev/gpg-key.pub | gpg --dearmor | sudo tee /etc/apt/keyrings/mise-archive-keyring.gpg 1>/dev/null
echo "deb [signed-by=/etc/apt/keyrings/mise-archive-keyring.gpg arch=amd64] https://mise.jdx.dev/deb stable main" | sudo tee /etc/apt/sources.list.d/mise.list

# Add repo for Github app
wget -qO - https://mirror.mwt.me/shiftkey-desktop/gpgkey | gpg --dearmor | sudo tee /etc/apt/keyrings/mwt-desktop.gpg >/dev/null
sudo sh -c 'echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/mwt-desktop.gpg] https://mirror.mwt.me/shiftkey-desktop/deb/ any main" > /etc/apt/sources.list.d/mwt-desktop.list'

# Now install everything
sudo apt update
sudo apt --yes install "${packages[@]}" || {
  echo 'Software install failed!'
  exit 1
}

sudo npm install -g tree-sitter-cli

# Install Flatpaks
flatpak install -y \
  eu.betterbird.Betterbird \
  org.apache.directory.studio \
  org.telegram.desktop \
  md.obsidian.Obsidian
# 	org.mozilla.Thunderbird

# Neovim is installed by hand for now: the package sources lag behind and there is
# no vendor repository with the current release. To install it:
# curl -fL https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.appimage -o /tmp/nvim &&
#   sudo install -m 755 /tmp/nvim /usr/local/bin/nvim
