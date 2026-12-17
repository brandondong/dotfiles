#!/bin/sh
set -e

has_sudo_access=false
./has_sudo_access.sh && has_sudo_access=true

if ${has_sudo_access}; then
  ./pacman_install.sh \
    alacritty \
    kate \
    gedit \
    dolphin \
    mpv \
    ttf-fira-code \
    noto-fonts \
    noto-fonts-cjk \
    wl-clipboard
fi

clone_repo() {
  repo_path="../$1"
  if [ ! -d "${repo_path}" ]; then
    git clone "https://github.com/brandondong/$1.git" "${repo_path}"
  fi
}
clone_repo wallpapers
clone_repo extensions

if ${has_sudo_access}; then
  ./aur_install.sh google-chrome
fi
