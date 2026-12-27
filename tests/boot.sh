#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source install/boot.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/kernel"
cmd=$tmp/kernel/cmdline
luks=12345678-1234-1234-1234-123456789abc
findfs() { [[ $1 == PARTUUID=test ]] && echo /dev/vda2; }
cryptsetup() { [[ $* == 'luksUUID /dev/vda2' ]] && echo "$luks"; }
echo 'HOOKS=(base udev block encrypt filesystems)' > "$tmp/mkinitcpio.conf"
echo 'cryptdevice=PARTUUID=test:cryptroot root=/dev/mapper/cryptroot rootflags=subvol=@ rw' > "$cmd"
configure_boot "$tmp"
grep -Fxq 'HOOKS=(base systemd autodetect microcode modconf kms keyboard sd-vconsole block sd-encrypt filesystems fsck)' "$tmp/mkinitcpio.conf"
expected="rd.luks.name=$luks=cryptroot root=/dev/mapper/cryptroot rootflags=subvol=@ rw quiet"
[[ $(cat "$cmd") == "$expected" ]]
configure_boot "$tmp"
[[ $(cat "$cmd") == "$expected" ]]
for spec in PARTUUID=missing:root /dev/vda1:root /dev/vda2:wrong /dev/vda2:root:discard; do
    echo "cryptdevice=$spec root=/dev/mapper/root" > "$cmd"
    cp "$cmd" "$tmp/before"
    if configure_boot "$tmp"; then exit 1; fi
    cmp "$cmd" "$tmp/before"
done
