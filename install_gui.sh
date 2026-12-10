#!/bin/sh
set -e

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

clone_repo() {
  repo_path="../$1"
  if [ ! -d "${repo_path}" ]; then
    git clone "https://github.com/brandondong/$1.git" "${repo_path}"
  fi
}
clone_repo wallpapers
clone_repo extensions

./aur_install.sh google-chrome
