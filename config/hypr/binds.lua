-- ============================================================
--  BRACIA · binds.lua — scorciatoie da tastiera e mouse.
--  https://wiki.hypr.land/configuring/core/binds/
-- ============================================================

-- Programmi
local terminal    = "ghostty"
local fileManager = "GTK_THEME=Adwaita:dark nemo"
-- local fileManager = "dolphin"
local browser     = "brave"
local editor      = "code"

local mainMod = "SUPER"

-- ---- Avvio applicazioni ----
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
hl.bind(mainMod .. " + M",      hl.dsp.exec_cmd("$HOME/.config/wlogout/launch.sh"))
hl.bind(mainMod .. " + L",      hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd("hyprlauncher --toggle"))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + T",      hl.dsp.exec_cmd("Telegram"))
hl.bind(mainMod .. " + G",      hl.dsp.exec_cmd(editor))

-- ---- Gestione finestre / layout ----
hl.bind(mainMod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P",      hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J",      hl.dsp.layout("togglesplit"))    -- solo dwindle

-- ---- Focus con mainMod + frecce ----
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- ---- Workspace: mainMod + [0-9] · sposta: mainMod + SHIFT + [0-9] ----
for i = 1, 10 do
    local key = i % 10 -- 10 -> tasto 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- ---- Workspace speciale (scratchpad) ----
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- ---- Scorri workspace con mainMod + rotella ----
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- ---- Sposta/ridimensiona con mainMod + LMB/RMB ----
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ---- Tasti multimediali laptop (volume + luminosità) ----
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- ---- Screenshot (~/.config/hypr/scripts/screenshot.sh) ----
hl.bind("Print",                     hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh --output"))
hl.bind(mainMod .. " + Print",       hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh --area"))
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh --window"))

-- ---- Registrazione schermo ----
hl.bind(mainMod .. " + CTRL + Print",          hl.dsp.exec_cmd("wf-recorder -f ~/Videos/recording_$(date '+%Y%m%d-%H%M%S').mp4 &"))
hl.bind(mainMod .. " + SHIFT + CTRL + Print",  hl.dsp.exec_cmd("pkill -SIGINT wf-recorder"))

-- ---- Media (playerctl) ----
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- ---- Screensaver Omarchy (Super+F12) ----
hl.bind(mainMod .. " + F12", hl.dsp.exec_cmd("$HOME/.local/share/omarchy/bin/omarchy-launch-screensaver"))

-- ---- Wallpaper Ising (Super+Ctrl+W): rigenera con seed casuale e applica ----
hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/ising-wallpaper.py"))

-- ---- Viewer scorciatoie (Super+K) ----
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd("ghostty --title=keybinds-viewer -e $HOME/.config/hypr/scripts/keybinds.py"))

-- ---- Control Center quickshell (Super+N: toggle · Super+Shift+N: Bluetooth) ----
hl.bind(mainMod .. " + N",        hl.dsp.exec_cmd("quickshell ipc call cc toggle"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("quickshell ipc call cc toggleBluetooth"))
