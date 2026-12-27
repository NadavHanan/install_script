#!/usr/bin/env bash
# Arch installer, part 2. Run by install.sh inside the new system (arch-chroot).
# archinstall already did: disk, bootloader, user, pipewire, bluetooth, cups,
# iwd networking, power-profiles-daemon, ufw and the ly login screen (see
# archinstall/config.json). This adds the desktop on top.
# Args: <username> <git name> <git email>
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

USERNAME="$1"
GIT_NAME="$2"
GIT_EMAIL="$3"
HOME_DIR="/home/$USERNAME"

# ---- packages -----------------------------------------------------------
source "$REPO/install/packages.sh"
pacman -Syu --needed --noconfirm "${PKGS[@]}"

# ---- system -------------------------------------------------------------
systemctl enable fstrim.timer plocate-updatedb.timer docker.socket
usermod -aG docker "$USERNAME"
systemctl --global enable wob.socket   # volume/brightness bar, started on first use

# zsh looks for its config in ~/.config/zsh instead of ~
echo 'export ZDOTDIR="$HOME/.config/zsh"' > /etc/zsh/zshenv
chsh -s /usr/bin/zsh "$USERNAME"

# Quiet boot: the kernel parameters are built into the boot image, so rebuild it
sed -i 's/$/ quiet/' /etc/kernel/cmdline
mkinitcpio -P

# Log in without a password at boot: the disk password was just typed anyway.
# Ly still asks after a logout, with the cursor already on the password.
sed -i "s/^auto_login_user *=.*/auto_login_user = $USERNAME/
        s/^auto_login_session *=.*/auto_login_session = hyprland-uwsm/
        s/^default_input *=.*/default_input = password/" /etc/ly/config.ini
grep -qx "auto_login_user = $USERNAME" /etc/ly/config.ini
grep -qx "auto_login_session = hyprland-uwsm" /etc/ly/config.ini

# Fingerprint for sudo, only if a reader is present. (hyprlock talks to
# fprintd by itself, see hyprlock.conf.) Enroll later with: fprintd-enroll
# Synaptics 06cb:00bd has no product string. USB uevent IDs omit leading zeros.
if grep -qi 'finger\|goodix\|validity' /sys/bus/usb/devices/*/product 2>/dev/null ||
   grep -qiE '^PRODUCT=0?6cb/0{0,2}bd/' /sys/bus/usb/devices/*/uevent 2>/dev/null; then
    sed -i '1i auth sufficient pam_fprintd.so' /etc/pam.d/sudo
fi

# ---- user ---------------------------------------------------------------
rm -f "$HOME_DIR"/.bash*   # bash skeleton files; the shell is zsh

cp -rT "$REPO/dotfiles" "$HOME_DIR/.config"
install -Dm755 -t "$HOME_DIR/.local/bin" "$REPO"/bin/*
cp "$REPO/install/POST_INSTALL.md" "$HOME_DIR/"

git config --file "$HOME_DIR/.config/git/config" user.name  "$GIT_NAME"
git config --file "$HOME_DIR/.config/git/config" user.email "$GIT_EMAIL"

chown -R "$USERNAME:$USERNAME" "$HOME_DIR"
sudo -u "$USERNAME" xdg-user-dirs-update   # ~/Documents, ~/Pictures, ...

# ---- downloads: nice to have, don't fail the install over them ----------
curl -fsSL -o "$HOME_DIR/.config/hypr/wallpaper.png" \
    "https://raw.githubusercontent.com/LagrangianLad/arch-minimal-wallpapers/main/wallpapers/hd/kitty.png" \
    && chown "$USERNAME:$USERNAME" "$HOME_DIR/.config/hypr/wallpaper.png" \
    || echo "warning: wallpaper download failed"
"$REPO/bin/install_hebrew_fonts" \
    || echo "warning: Hebrew fonts failed, run install_hebrew_fonts later"
