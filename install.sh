#!/bin/sh
set -e

if [ "$(id -u)" = 0 ]; then
  echo "This script should not be run as root." >&2
  exit 1
fi

# Might have cloned during root setup, fix the owner.
if [ "$(stat -c '%u' .)" = 0 ]; then
  echo "Setting directory owner to current user."
  sudo chown -R "$(id -u):$(id -g)" .
fi

has_sudo_access=false
./has_sudo_access.sh && has_sudo_access=true

if ${has_sudo_access}; then
  ./pacman_install.sh \
    git \
    lazygit \
    git-delta \
    fish \
    starship \
    zoxide \
    msedit \
    stow \
    ripgrep \
    fzf \
    fd \
    reflector \
    arch-install-scripts # For arch-chroot.

  if ! locale -a | rg -Fxq 'en_US.utf8'; then
    echo "Generating locales."
    echo "en_US.UTF-8 UTF-8" | sudo tee /etc/locale.gen >/dev/null
    sudo locale-gen
  fi

  timezone="America/Vancouver"
  if ! readlink -f /etc/localtime | rg -Fq "${timezone}"; then
    echo "Setting timezone to ${timezone}."
    sudo timedatectl set-timezone "${timezone}"
  fi
fi

# Stow configuration files.
stow -d "home" -t "${HOME}" --no-folding --restow --adopt .
stow -d "home_assume_unchanged" -t "${HOME}" --no-folding --restow --adopt .

# Set login shell if not already fish (https://stackoverflow.com/a/11059152).
fish_path="/usr/bin/fish"
if [ "$(getent passwd "${LOGNAME}" | cut -d: -f7)" != "${fish_path}" ]; then
  echo "Updating login shell."
  chsh -s "${fish_path}"
fi

if ${has_sudo_access}; then
  # Enable/disable services.
  start_service() {
    if ! systemctl is-enabled "$1" --quiet; then
      sudo systemctl enable --now "$1"
    fi
  }
  stop_service() {
    if systemctl is-enabled "$1" --quiet; then
      sudo systemctl disable --now "$1"
    fi
  }
  start_service reflector.timer # Updating mirror list (https://wiki.archlinux.org/title/Reflector#systemd_timer).
  stop_service paccache.timer   # Managed manually in system upgrade script (https://wiki.archlinux.org/title/Pacman#Cleaning_the_package_cache).

  # Set up Btrfs snapshots.
  if findmnt -n -o FSTYPE --target / | rg -Fxq btrfs; then
    ./pacman_install.sh snapper
    snapper --csvout --no-headers list-configs --columns config | rg -Fxv "root" | xargs -I{} sudo snapper -c '{}' delete-config
    if ! rg -Fq 'NUMBER_LIMIT="5"' /etc/snapper/configs/root; then
      echo "Updating snapper config."
      sudo snapper set-config "NUMBER_LIMIT=5" "NUMBER_LIMIT_IMPORTANT=5" "NUMBER_MIN_AGE=0" "TIMELINE_CREATE=no" "TIMELINE_LIMIT_DAILY=0" "TIMELINE_LIMIT_HOURLY=0" "TIMELINE_LIMIT_MONTHLY=0" "TIMELINE_LIMIT_QUARTERLY=0" "TIMELINE_LIMIT_WEEKLY=0" "TIMELINE_LIMIT_YEARLY=0" "TIMELINE_MIN_AGE=0"
      stop_service snapper-timeline.timer
      stop_service snapper-cleanup.timer # Will manually invoke cleanup in scripts.
      sudo snapper cleanup all
    fi
  fi
fi
