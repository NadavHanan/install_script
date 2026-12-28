# After the install

Everything here is configured in `~/.config` and `~/.local/bin`. Keybinds
are in `~/.config/hypr/bindings.lua`; Super+Alt+Space opens the menu of
helper scripts.

## First steps

At boot you type only the disk password; ly then logs you in to Hyprland by
itself. After a logout ly does ask for the password.

Press Super+Return and run `setup` as your normal user. For an individual
step or retry, use `setup --aur`, `setup --personal` or `setup --backup`.
AUR builds and installs accept defaults automatically. sudo may still prompt for authentication.
Before Tofi and Zen are installed, Super+Space uses fzf and Super+B uses Chromium.

```sh
fprintd-enroll                     # if you have a fingerprint reader
```

## Passwords (`pass`)

`setup` does not restore these. Restore the old GPG key and password store
**before** creating any new key. Run `setup --personal` first, for SSH access:

```sh
HOST=nadavh@100.84.192.71
SRC=/backup/laptop/reinstall-20261223/home.20261223T2210/nadav   # or a newer backup
gpgconf --kill all
rsync -a $HOST:$SRC/.gnupg $HOST:$SRC/.password-store ~/
gpg -K               # should list your key
pass show <entry>    # should print a password
```

If the server is unavailable, the encrypted `KEYS` USB holds another copy;
its `README.txt` says where everything goes.

Only if there is nothing to restore, start from scratch:

```sh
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
- The keyring (secrets saved by apps) can't unlock by itself, since no login
  password is typed at boot. When asked to create it, leave the password empty:
  no more prompts, and the disk encryption protects it.
- Fingerprint works for `sudo` (one line at the top of `/etc/pam.d/sudo`)
  and the lock screen, only if a reader was detected at install time. The disk
  password is always typed. Not every reader is supported by
  libfprint; check `fprintd-list $USER`.
- Nothing is backed up until you run `setup-backup`. The target must be
  btrfs to receive snapshots.
- Passwords: `passmenu-tofi` copies a password, `passmenu-tofi user` the
  login. 2FA codes: `pass otp <entry>`.
- Todoist: Super+T opens your tasks. Store the API token in GNOME Keyring with
  `secret-tool store --label="Todoist API token" service todoist account personal` (Todoist > Settings > Integrations > Developer).

## Restore personal files

After Tailscale and SSH are available, run `setup-personal preview` to inspect
the selected files and `setup-personal restore` to copy missing files only.
The normal setup also runs that restore. It prefers ~/laptop-personal on the
server and falls back to the December 23 home snapshot for nadav.
Set PERSONAL_SOURCE to another server-side home directory to override this.
Only the listed paths are requested. Projects and chat histories need a separate restore.
