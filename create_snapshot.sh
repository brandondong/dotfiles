#!/bin/sh
set -e

if findmnt -n -o FSTYPE --target / | rg -Fxq btrfs; then
  ./pacman_install.sh snapper
  snapshot=$(sudo snapper create -d "$1" --cleanup-algorithm number --print-number)
  echo "Created snapshot ${snapshot}."
  sudo snapper cleanup all
  sudo snapper list
fi
