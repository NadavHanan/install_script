# After the install

Everything here is configured in `~/.config` and `~/.local/bin`. Keybinds
are in `~/.config/hypr/bindings.lua`; Super+Alt+Space opens the menu of
helper scripts.

## First steps

At the first login screen (ly), pick the session **Hyprland (uwsm-managed)**.
It is remembered after that.

The installer does not do these for you:

```sh
setup-personal                     # tailscale, ssh key, GitHub, rclone, AI tools
fprintd-enroll                     # if you have a fingerprint reader
setup-backup                       # btrfs snapshots + optional off-site copy

# password store: needs a GPG key first
gpg --full-generate-key
pass init <your email>
gpg --export-secret-keys -a <your email> > pass-key-backup.asc
```

**Keep that key backup somewhere safe**: `pass` has no password recovery.

## Good to know

- The firewall (`ufw`) blocks incoming connections and `sshd` is off. To
  allow ssh in: `sudo systemctl enable --now sshd && sudo ufw allow ssh`.
- Wifi is `iwd` only, no NetworkManager: `impala` (TUI) or `iwctl`.
  Bluetooth: `bluetui`. Audio: `wiremix`.
- The keyring unlocks with your login password (ly's PAM file does this). It is created on first use;
  give it the same password or it won't auto-unlock.
- Fingerprint works for `sudo` (one line at the top of `/etc/pam.d/sudo`)
  and the lock screen, only if a reader was detected at install time. Login
  at boot always takes the password. Not every reader is supported by
  libfprint; check `fprintd-list $USER`.
- Nothing is backed up until you run `setup-backup`. The target must be
  btrfs to receive snapshots.
- Passwords: `passmenu-tofi` copies a password, `passmenu-tofi user` the
  login. 2FA codes: `pass otp <entry>`.
