hl.on("hyprland.start", function()
  hl.exec_cmd("uwsm-app -- hypridle")
  hl.exec_cmd("uwsm-app -- swaybg -i ~/.config/hypr/wallpaper.png -m fill")
  hl.exec_cmd("uwsm-app -- mako")
  hl.exec_cmd("uwsm-app -- udiskie --smart-tray")                -- automount USB disks
  hl.exec_cmd("uwsm-app -- wl-paste --watch cliphist store")     -- clipboard history
  -- polkit agent: without it, GUI privilege prompts (udiskie, …) never show
  hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
  hl.exec_cmd("pkill waybar; uwsm-app -- waybar")
  -- dark mode for GTK4 apps (GTK3 is in ~/.config/gtk-3.0/settings.ini)
  hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark")
  hl.exec_cmd(Browser)
end)
