#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source install/disk.sh
lsblk() { printf '%s\n' "$sample"; }
base='{"blockdevices":[{"type":"disk","path":"/dev/vda","size":53687091200,"rm":false,"ro":false,"mountpoints":[null],"serial":"TEST"}]}'
sample=$base
check_disk /dev/vda
for change in '.type="part"' '.tran="usb"' '.ro=true' '.rm=true' '.size=1000' \
    '.children=[{"type":"part","mountpoints":["/run/archiso/bootmnt"]}]' \
    '.children=[{"type":"part","children":[{"type":"crypt","mountpoints":[null]}]}]'; do
    sample=$(jq ".blockdevices[0] |= ($change)" <<<"$base")
    if check_disk /dev/vda; then echo "Unexpected pass: $change"; exit 1; fi
done
