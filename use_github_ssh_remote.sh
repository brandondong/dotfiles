#!/bin/sh
set -e

switch_to_ssh() {
  if [ ! -d "$1" ]; then
    return 0
  fi

  ssh_url="git@github.com:brandondong/$2.git"
  existing_url=$(git -C "$1" config --get remote.origin.url)

  if [ "${existing_url}" != "${ssh_url}" ]; then
    git -C "$1" remote set-url origin "${ssh_url}"
    echo "Set repository url to '${ssh_url}'."
    if ! git -C "$1" fetch origin master; then
      echo "Test fetch failed, resetting url to '${existing_url}'." >&2
      git -C "$1" remote set-url origin "${existing_url}"
      return 1
    fi
  fi
}

switch_to_ssh . dotfiles
switch_to_ssh ../wallpapers wallpapers
switch_to_ssh ../extensions extensions
