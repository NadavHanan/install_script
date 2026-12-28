# Shared by preflight and the installed system.
PKGS=(
    base-devel git openssh man-db man-pages fwupd
    less unzip wget usbutils plocate wireless-regdb

    # Intel graphics: Vulkan + hardware video decoding
    mesa vulkan-intel intel-media-driver

    # Intel audio firmware and webcam controls
    sof-firmware v4l-utils

    # compositor (ly starts it, see chroot.sh)
    uwsm hyprland hypridle hyprlock
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    qt5-wayland qt6-wayland polkit-gnome

    # desktop pieces: bar, notifications, volume/brightness bar, wallpaper,
    # screenshots, clipboard, color picker, ocr
    waybar mako libnotify wob swaybg brightnessctl
    grim slurp wl-clipboard cliphist udiskie hyprpicker
    tesseract tesseract-data-eng tesseract-data-heb

    # Todoist window (bin/todo)
    quickshell

    # TUIs behind the bar: wifi, bluetooth, audio
    impala bluetui wiremix

    # apps
    foot nautilus gvfs file-roller zathura zathura-pdf-mupdf imv mpv
    chromium libreoffice-fresh anki yazi yt-dlp imagemagick rclone
    xdg-utils xdg-user-dirs adwaita-cursors adwaita-icon-theme
    ttf-cascadia-code otf-font-awesome

    # shell + cli
    zsh zsh-syntax-highlighting zsh-completions fzf neovim tmux
    eza ripgrep fd bat jq btop fastfetch tealdeer libqalculate
    github-cli typst uv

    # dev + study
    docker docker-compose clang r octave

    # passwords + fingerprint
    pass pass-otp gnome-keyring libsecret fprintd
)
