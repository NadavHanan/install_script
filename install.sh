#!/usr/bin/env bash
# Arch installer, part 1. Run as root from a git clone on the Arch ISO.
# Asks a few questions, lets archinstall build the base system, then runs
# install/chroot.sh inside it for everything else.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

pacman -Sy --noconfirm --needed jq   # only used to build the two JSON files below

# ---- questions ----------------------------------------------------------
read -rp  "Username: "  USERNAME
read -rp  "Git name: "  GIT_NAME
read -rp  "Git email: " GIT_EMAIL
# One password for the user, root and disk encryption.
while true; do
    read -rsp "Password: " PASSWORD; echo
    read -rsp "Password again: " PASSWORD2; echo
    [[ -n "$PASSWORD" && "$PASSWORD" == "$PASSWORD2" ]] && break
    echo "Empty or not matching, try again."
done

lsblk -dno PATH,SIZE,MODEL
read -rp "Disk to WIPE and install on (e.g. /dev/nvme0n1): " DISK
[[ -b "$DISK" ]] || { echo "$DISK is not a disk" >&2; exit 1; }
read -rp "Everything on $DISK will be deleted. Type 'yes' to continue: " answer
[[ "$answer" == yes ]] || exit 0

# ---- archinstall --------------------------------------------------------
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# config.json is static except for the disk. archinstall has no "rest of the
# disk" size, so compute it: the root partition starts at 1025 MiB (after the
# 1 GiB /boot) and must leave the last MiB free for the backup GPT header.
DISK_MIB=$(( $(lsblk -bdno SIZE "$DISK") / 1024 / 1024 ))
jq --arg disk "$DISK" --argjson root_mib "$(( DISK_MIB - 1025 - 1 ))" '
    .disk_config.device_modifications[0].device = $disk
    | .disk_config.device_modifications[0].partitions[1].size.value = $root_mib
    ' "$REPO/archinstall/config.json" > "$TMP/config.json"

jq -n --arg user "$USERNAME" --arg pw "$PASSWORD" '{
    users: [{username: $user, "!password": $pw, sudo: true}],
    "!root-password": $pw,
    encryption_password: $pw
    }' > "$TMP/creds.json"

# Installs to /mnt and leaves it mounted.
archinstall --config "$TMP/config.json" --creds "$TMP/creds.json" --silent

# ---- everything else, inside the new system -----------------------------
mkdir -p /mnt/root/repo
mount --bind "$REPO" /mnt/root/repo
arch-chroot /mnt bash /root/repo/install/chroot.sh "$USERNAME" "$GIT_NAME" "$GIT_EMAIL"
umount /mnt/root/repo
rmdir /mnt/root/repo

echo "Done. Reboot when ready."
