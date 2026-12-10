#!/bin/sh
set -e

if ! yay -Qq "$@" >/dev/null 2>&1; then
  yay -Sa --needed --noconfirm "$@"
fi
