-- ============================================================
--  BRACIA · rules.lua — window rules + layer rules.
--  https://wiki.hypr.land/configuring/core/rules/
-- ============================================================

-- Ignora le richieste di maximize da tutte le app (comodo col tiling)
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix problemi di drag con XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- ---- Layer rules Quickshell (glassmorphism su barra/pannelli) ----
hl.layer_rule({
    name  = "blur-quickshell",
    match = { namespace = "^quickshell$" },
    blur  = true,
    xray  = false,
    ignore_alpha = 0.2,
})

-- ---- Regole finestre specifiche ----

-- hyprland-run
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

-- btop flottante via EWW (80x24, pin)
hl.window_rule({
    name  = "float-btop",
    match = { title = "^floating-btop$" },
    float = true,
    pin   = true,
})

-- Omarchy screensaver (fullscreen + pin)
hl.window_rule({
    name  = "omarchy-screensaver-fullscreen",
    match = { class = "org.omarchy.screensaver" },
    fullscreen = true,
    pin = true,
})

-- Viewer scorciatoie (flottante)
hl.window_rule({
    name  = "float-keybinds",
    match = { title = "^keybinds-viewer$" },
    float = true,
    size  = "800 520",
})
