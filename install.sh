#!/usr/bin/env bash
# Run as root on the Arch live ISO. --check never starts disk operations.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$REPO/install/packages.sh"
source "$REPO/install/disk.sh"
case ${1:-} in ""|--check) ;; *) echo "Usage: $0 [--check]" >&2; exit 2;; esac
[[ $EUID == 0 && -d /run/archiso && -d /sys/firmware/efi ]] || {
    echo "Boot the Arch live ISO in UEFI mode and run as root." >&2; exit 1; }
LOG=$(mktemp /var/log/arch-setup-XXXXXXXX)
step() { printf '%s %s\n' "$(date -Is)" "$1" | tee -a "$LOG"; }
TMP=$(mktemp -d /run/arch-setup-XXXXXXXX)
bound=0
cleanup() {
    local rc=$?
    if (( bound )); then
        umount /mnt/root/repo && rmdir /mnt/root/repo || rc=1
    fi
    rm -rf "$TMP"
    step "Exit status $rc"
    exit "$rc"
}
trap cleanup EXIT
step "Preflight. Log: $LOG"
[[ $(pacman -Q archinstall) == 'archinstall 4.5-'* ]] || {
    echo "Use the December 2026 ISO with archinstall 4.5." >&2; exit 1; }
command -v jq >/dev/null
curl -fsSL --max-time 20 https://geo.mirror.pkgbuild.com/core/os/x86_64/core.db -o /dev/null
pacman -Sy --noconfirm
pacman -Sp --print-format '%n' "${PKGS[@]}" >/dev/null
lsblk -d -o PATH,SIZE,MODEL,SERIAL,TRAN
read -rp "Whole internal disk (e.g. /dev/nvme0n1): " DISK
[[ $DISK == /dev/* && -b $DISK ]] || exit 1
identity=$(check_disk "$DISK") || {
    echo "Refusing a busy, USB, removable, read-only, small or invalid disk." >&2; exit 1; }
if findmnt -rn -o TARGET | grep -E '^/mnt(/|$)' >/dev/null; then
    echo "/mnt is already in use" >&2; exit 1
fi
DISK_MIB=$(( $(jq -r '.[1]' <<<"$identity") / 1024 / 1024 ))
jq --arg disk "$DISK" --argjson root_mib "$((DISK_MIB - 1026))" '
    .disk_config.device_modifications[0].device = $disk
    | .disk_config.device_modifications[0].partitions[1].size.value = $root_mib
    ' "$REPO/archinstall/config.json" > "$TMP/config.json"

if [[ ${1:-} == --check ]]; then
    USERNAME=vmtest
    PASSWORD=$(cat /proc/sys/kernel/random/uuid)
else
    read -rp "Username: " USERNAME
    [[ $USERNAME =~ ^[a-z_][a-z0-9_-]{0,30}$ && $USERNAME != root ]] || exit 1
    read -rp "Git name: " GIT_NAME
    read -rp "Git email: " GIT_EMAIL
    read -rsp "Password: " PASSWORD; echo
    read -rsp "Password again: " PASSWORD2; echo
    [[ -n "$PASSWORD" && "$PASSWORD" == "$PASSWORD2" ]] || exit 1
fi
printf '%s' "$PASSWORD" | jq -Rs --arg user "$USERNAME" '{
    users: [{username: $user, "!password": ., sudo: true}],
    "!root-password": ., encryption_password: .
}' > "$TMP/creds.json"
unset PASSWORD PASSWORD2
args=(--config "$TMP/config.json" --creds "$TMP/creds.json" --silent)
step "Validate archinstall configuration"
python "$REPO/install/validate.py" "$DISK" "${args[@]}"
if [[ ${1:-} == --check ]]; then
    step "Checks passed. No disk changes."
    exit 0
fi
lsblk -d -o PATH,SIZE,MODEL,SERIAL "$DISK"
read -rp "Type WIPE $DISK to erase all data on this disk: " answer
[[ $answer == "WIPE $DISK" ]] || exit 1
current=$(check_disk "$DISK")
[[ $current == "$identity" ]] || exit 1
step "Install base system"
archinstall "${args[@]}"
mountpoint -q /mnt && mountpoint -q /mnt/boot && mountpoint -q /mnt/home &&
    [[ -x /mnt/usr/bin/bash ]] || { echo "Incomplete target mounts" >&2; exit 1; }
step "Configure desktop"
mkdir /mnt/root/repo
mount --bind "$REPO" /mnt/root/repo
bound=1
arch-chroot /mnt bash /root/repo/install/chroot.sh "$USERNAME" "$GIT_NAME" "$GIT_EMAIL"
step "Installation finished"
cat "$LOG" >> /mnt/var/log/arch-setup.log
echo "Done. Reboot, log in and run setup."
