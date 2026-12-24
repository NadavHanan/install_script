#!/usr/bin/env bash
# Local KVM test machine. Only the qcow2 image is a writable guest disk.
set -euo pipefail
cd "$(dirname "$0")/.."
vm="$HOME/.local/share/arch-install-test"
efi=/usr/share/edk2/x64
mkdir -p -m700 "$vm"
exec 9>"$vm/lock"
flock -n 9 || { echo "VM already running"; exit 1; }
[[ -r /dev/kvm && -w /dev/kvm && -f "$vm/live.iso" ]]
[[ -f $vm/disk.qcow2 ]] || qemu-img create -f qcow2 "$vm/disk.qcow2" 50G
[[ -f $vm/vars.fd ]] || cp "$efi/OVMF_VARS.4m.fd" "$vm/vars.fd"
args=()
case ${1:-live} in
    live|check)
        stage=$(mktemp -d)
        trap 'rm -rf "$stage"' EXIT
        git ls-files -co --exclude-standard -z -- install.sh archinstall install bin dotfiles |
            tar --null -T - -cf - | tar -C "$stage" -xf -
        [[ ! -e $stage/dotfiles/zsh/secrets.zsh ]]
        genisoimage -quiet -R -V INSTALL_SRC -o "$vm/source.iso" "$stage"
        args+=(-boot once=d -drive "file=$vm/live.iso,media=cdrom,readonly=on,format=raw"
               -drive "file=$vm/source.iso,media=cdrom,readonly=on,format=raw")
        if [[ ${1:-} == check ]]; then
            args+=(-display none -monitor "unix:$vm/monitor,server=on,wait=off" -serial "file:$vm/serial.log")
        fi ;;
    boot) ;;
    boot-check) args+=(-display none -monitor "unix:$vm/monitor,server=on,wait=off" -serial "file:$vm/boot.log") ;;
    *) exit 2 ;;
esac
qemu-system-x86_64 -name arch-test -machine q35,accel=kvm -cpu host -smp 4 -m 4096 \
    -drive "if=pflash,format=raw,readonly=on,file=$efi/OVMF_CODE.4m.fd" \
    -drive "if=pflash,format=raw,file=$vm/vars.fd" \
    -drive "file=$vm/disk.qcow2,format=qcow2,if=none,id=testdisk" -device virtio-blk-pci,drive=testdisk,serial=ARCH_TEST_ONLY \
    -nic user,model=virtio-net-pci -vga virtio "${args[@]}"
