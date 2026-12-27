# my-arch

Installs Arch Linux with a small Hyprland desktop (Hebrew + RTL support).
`archinstall` builds the base system, one script adds the rest.

## Usage

Boot the Arch ISO, get online (`iwctl`), then:

```bash
pacman -Sy git
git clone https://github.com/NadavHanan/install_script.git
cd install_script
./install.sh
```

It asks for a username, git identity, one password (user, root and disk
encryption) and the disk to wipe.

## How it works

1. `install.sh` (on the ISO) asks the questions and runs `archinstall` with
   `archinstall/config.json`: LUKS + btrfs, systemd-boot, pipewire,
   bluetooth, cups, iwd, power-profiles-daemon, ufw, ly login screen
   (logs in by itself at boot, after the disk password).
2. `install/chroot.sh` configures systemd and sd-encrypt in the initramfs for early TPM initialization, installs official packages, enables services and copies the desktop configuration.
3. After login, open Foot with Super+Return and run `setup` as your user.
   It runs the following steps in order. To run a single step use its flag.

| Command | Action |
| --- | --- |
| `setup --aur` | Build yay-bin if needed and install AUR packages with `--noconfirm`. sudo may still ask for authentication |
| `setup --personal` | Configure Tailscale, SSH, selected personal files, GitHub and rclone |
| `setup --backup` | Choose the btrbk destination and run the first backup |

A failed step is reported at the end with its retry command. Until Tofi and
Zen are available, Super+Space opens a Foot/fzf command picker and Super+B
opens Chromium. Run `setup-personal push` on an old machine to refresh the
personal files on the home server.

## Layout

- `install.sh` — part 1, runs on the ISO.
- `archinstall/config.json` — base system settings; only the disk is filled
  in at install time.
- `install/chroot.sh` — part 2. See `install/packages.sh` for official packages and `bin/setup-aur` for optional packages.
- `install/POST_INSTALL.md` — notes copied to `~`: keybinds, first steps.
- `dotfiles/` — copied as-is to `~/.config/`.
- `bin/` — small scripts (menus, volume, screenshot, …), copied to
  `~/.local/bin/`.

To swap a tool, change the package in `install/chroot.sh` and its name in:

- `dotfiles/hypr/hyprland.lua` — terminal, browser, menu, file manager.
- `bin/tui` — the terminal used for floating TUI windows.
- `dotfiles/mimeapps.list` — default apps for links and file types.

Font: `dotfiles/fontconfig/fonts.conf`. Colors are repeated in foot, waybar
and mako (black background; text is white in waybar, `#c0caf5` elsewhere).

## Test before wiping

Use the December 2026 Arch x86_64 ISO (archinstall 4.5). Boot with UEFI.
Run `./install.sh --check` first. This synchronizes package metadata in
the live environment, parses the actual disk layout using disposable credentials
and stops before any partition changes. It accepts idle, non-removable internal
disks of at least 32 GiB. A real install requires typing `WIPE /dev/…`
with the exact target path. The live stage log is under /var/log/arch-setup-*.
After success, see /var/log/arch-setup.log for the installer stage log.

For local testing, put the verified ISO in ~/.local/share/arch-install-test/live.iso
and run `bash tests/vm.sh` on a KVM host with QEMU, edk2-ovmf and genisoimage.
It uses 4 vCPUs, 4 GiB of RAM, private EFI variables and a reusable 50 GiB
sparse qcow2 disk. The second CD contains the current working copy including
new files in the installer directories. Use dummy credentials in the VM.

Inside the live guest run:

```sh
mkdir -p /run/src
mount -r /dev/disk/by-label/INSTALL_SRC /run/src
cd /run/src
bash install.sh --check
# Select /dev/vda (serial ARCH_TEST_ONLY).
# For an actual test installation, run bash install.sh in the guest.
```

After shutting down the guest, run `bash tests/vm.sh boot` to boot from its disk.
