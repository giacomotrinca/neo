-- ============================================================
--  BRACIA · autostart.lua — processi avviati all'accesso.
--  https://wiki.hypr.land/configuring/core/autostart/
-- ============================================================

hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("$HOME/.config/quickshell/launch.sh")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprlauncher --daemon")
    hl.exec_cmd("openrgb --profile smooth")
end)
