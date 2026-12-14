#!/bin/sh
set -e

snapshot=$(sudo snapper create -d "Atomic system update target" --read-write --cleanup-algorithm number --print-number)

./pacman_install.sh rsync
sudo rsync -a --mkpath --delete /boot/ /bootbackup/

find_block_device() {
  findmnt -n -o SOURCE --target "$1" | sed "s/\[.*//"
}
root_block_device=$(find_block_device /)
home_block_device=$(find_block_device /home)
boot_block_device=$(find_block_device /boot)

sudo mount --mkdir -o "subvol=@/.snapshots/${snapshot}/snapshot" "${root_block_device}" /mnt
sudo mount --mkdir -o "subvol=@home" "${home_block_device}" /mnt/home
sudo mount --mkdir "${boot_block_device}" /mnt/boot
sudo mount --mkdir -o "subvol=@pkg" "${root_block_device}" /mnt/var/cache/pacman/pkg

# Chroot into the snapshot and update.
dotfiles_dir=$(pwd)
current_user=$(id -g)
./pacman_install.sh arch-install-scripts
sudo arch-chroot -u "${current_user}" /mnt /bin/bash -c "cd ${dotfiles_dir} && ./system_update.sh"
sudo umount -R /mnt

sudo snapper --ambit classic rollback -d 'Pre-update' --cleanup-algorithm number "${snapshot}"
sudo snapper delete "${snapshot}"
sudo snapper cleanup all
sudo snapper list
