#!/usr/bin/env bash
# Arch installer, part 2. Run by install.sh inside the new system (arch-chroot).
# archinstall already did: disk, bootloader, user, pipewire, bluetooth, cups,
# iwd networking. This adds the desktop on top.
# Args: <username> <git name> <git email>
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

USERNAME="$1"
GIT_NAME="$2"
GIT_EMAIL="$3"
HOME_DIR="/home/$USERNAME"

# ---- packages -----------------------------------------------------------
PKGS=(
    base-devel git openssh man-db man-pages fwupd

    # login + compositor
    greetd greetd-tuigreet uwsm hyprland hypridle hyprlock
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    qt5-wayland qt6-wayland polkit-gnome

    # desktop pieces: bar, notifications, volume/brightness bar, wallpaper
    waybar mako libnotify wob swaybg brightnessctl power-profiles-daemon
    grim slurp wl-clipboard cliphist udiskie

    # TUIs behind the bar: wifi, bluetooth, audio
    impala bluetui wiremix

    # apps
    foot nautilus gvfs file-roller zathura zathura-pdf-mupdf imv mpv
    xdg-utils xdg-user-dirs adwaita-cursors adwaita-icon-theme
    ttf-cascadia-code ttf-font-awesome

    # shell + cli
    zsh zsh-syntax-highlighting zsh-completions fzf neovim tmux
    eza ripgrep fd bat jq btop fastfetch tealdeer libqalculate
    github-cli typst uv gum

    # passwords + fingerprint
    pass pass-otp gnome-keyring fprintd
)
AUR_PKGS=(zen-browser-bin tofi ttf-ms-fonts)

pacman -Syu --needed --noconfirm "${PKGS[@]}"

# yay and makepkg refuse to run as root and call sudo themselves, so give the
# user passwordless sudo just for this step.
NOPASSWD=/etc/sudoers.d/install-nopasswd
echo "$USERNAME ALL=(ALL) NOPASSWD: ALL" > "$NOPASSWD"
trap 'rm -f "$NOPASSWD"' EXIT

sudo -u "$USERNAME" bash -c '
    set -e
    cd "$(mktemp -d)"
    git clone https://aur.archlinux.org/yay-bin.git .
    makepkg -si --noconfirm
'
sudo -u "$USERNAME" yay -S --needed --noconfirm "${AUR_PKGS[@]}"

# ---- system -------------------------------------------------------------
cp "$REPO/install/greetd.toml" /etc/greetd/config.toml
systemctl enable greetd.service power-profiles-daemon.service sshd.service fstrim.timer
systemctl --global enable wob.socket   # volume/brightness bar, started on first use

# zsh looks for its config in ~/.config/zsh instead of ~
echo 'export ZDOTDIR="$HOME/.config/zsh"' > /etc/zsh/zshenv
chsh -s /usr/bin/zsh "$USERNAME"

# Unlock gnome-keyring with the login password.
cat >> /etc/pam.d/greetd <<'EOF'
auth       optional     pam_gnome_keyring.so
session    optional     pam_gnome_keyring.so auto_start
EOF

# Fingerprint for sudo, only if a reader is present. (hyprlock talks to
# fprintd by itself, see hyprlock.conf.) Enroll later with: fprintd-enroll
if grep -qi 'finger\|goodix\|validity' /sys/bus/usb/devices/*/product 2>/dev/null; then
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
