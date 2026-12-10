#!/bin/sh
set -e

repo_path="../notes"
if [ ! -d "${repo_path}" ]; then
  git clone "git@github.com:brandondong/notes.git" "${repo_path}"
  ./pacman_install.sh unzip
  cd "${repo_path}"
  ./decrypt.sh
fi
