#!/bin/sh
set -e

ssh_github_key="${HOME}/.ssh/id_github"
if [ ! -f "${ssh_github_key}" ]; then
  ./pacman_install.sh openssh
  ssh-keygen -t ed25519 -N "" -C "github" -f "${ssh_github_key}"
fi

pub_file="${ssh_github_key}.pub"
echo "Public key (copy the whole line):"
cat "${pub_file}"

if command -v wl-copy >/dev/null 2>&1; then
  wl-copy <"${pub_file}"
  echo "Copied to clipboard."
fi
