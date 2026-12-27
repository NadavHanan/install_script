#!/usr/bin/env bash
# archinstall creates one LUKS root mapping. Keep its name and Btrfs options.
configure_boot() {
    local etc=$1 arg spec name device uuid
    local -a args
    local mapping= quiet=
    read -r -a args < "$etc/kernel/cmdline" || [[ ${#args[@]} -gt 0 ]] || return 1
    for arg in "${!args[@]}"; do
        case ${args[arg]} in
            cryptdevice=*)
                spec=${args[arg]#cryptdevice=}
                name=${spec#*:}
                spec=${spec%%:*}
                case $spec in
                    PARTUUID=*|UUID=*) device=$(findfs "$spec") || return 1 ;;
                    /dev/*) device=$spec ;;
                    *) echo "Unknown root device: $spec" >&2; return 1 ;;
                esac
                uuid=$(cryptsetup luksUUID "$device") || return 1
                args[arg]="rd.luks.name=$uuid=$name"
                ;;
            rd.luks.name=*)
                spec=${args[arg]#rd.luks.name=}
                uuid=${spec%%=*}
                name=${spec#*=}
                ;;
            quiet) quiet=yes; continue ;;
            *) continue ;;
        esac
        if [[ -n $mapping || ! $name =~ ^[a-zA-Z0-9_.+-]+$ ||
              ! $uuid =~ ^[[:xdigit:]]{8}(-[[:xdigit:]]{4}){3}-[[:xdigit:]]{12}$ ]]; then
            echo "Unsupported LUKS mapping" >&2
            return 1
        fi
        mapping=$name
    done
    if [[ -z $mapping || " ${args[*]} " != *" root=/dev/mapper/$mapping "* ]]; then
        echo "Cannot identify encrypted root in kernel command line" >&2
        return 1
    fi
    [[ $quiet ]] || args+=(quiet)
    # Initialize the TPM NvPCRs in the initrd, before switching to the real root.
    grep -q '^HOOKS=(.*)$' "$etc/mkinitcpio.conf" || return 1
    sed -i 's/^HOOKS=(.*)$/HOOKS=(base systemd autodetect microcode modconf kms keyboard sd-vconsole block sd-encrypt filesystems fsck)/' "$etc/mkinitcpio.conf" || return 1
    printf '%s\n' "${args[*]}" > "$etc/kernel/cmdline"
}
