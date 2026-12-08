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
   bluetooth, cups, iwd, power-profiles-daemon, ufw, ly login screen.
2. `install/chroot.sh` (inside the new system) installs packages (pacman,
   then AUR through yay), enables services, and copies the config in.

Nothing personal is installed or stored here. After the first boot,
`setup-personal` adds my own layer: tailscale, ssh key, GitHub login, rclone
and the AI coding tools.

## Layout

- `install.sh` — part 1, runs on the ISO.
- `archinstall/config.json` — base system settings; only the disk is filled
  in at install time.
- `install/chroot.sh` — part 2. **The package list lives here.**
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
