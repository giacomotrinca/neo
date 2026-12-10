-- ============================================================
--  BRACIA · options.lua — generali, decoration, layout, input,
--  variabili d'ambiente e permessi.
-- ============================================================

local C = require("colors")

hl.config({
    general = {
        gaps_in  = 3,
        gaps_out = 5,

        border_size = 1,

        col = {
            active_border   = C.accent_gradient,   -- gradiente braci (dalla palette)
            inactive_border = C.rgba.outline,      -- bordo "inciso" attenuato
        },

        resize_on_border = false,
        allow_tearing    = false,   -- vedi wiki Tearing prima di attivarlo
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 4,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },
})

-- Layout
hl.config({ dwindle  = { preserve_split = true } })            -- conviene quasi sempre
hl.config({ master   = { new_status = "master" } })
hl.config({ scrolling = { fullscreen_on_one_column = true } })

-- Misc
hl.config({
    misc = {
        force_default_wallpaper = -1,    -- 0/1 disabilita i wallpaper "mascotte"
        disable_hyprland_logo   = false,
    },
})

-- Input
hl.config({
    input = {
        kb_layout  = "it",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,               -- -1.0 .. 1.0, 0 = nessuna modifica

        touchpad = { natural_scroll = false },
    },
})

-- Gesture touchpad: 4 dita orizzontali = cambia workspace
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })

-- Config per dispositivo (esempio: mouse specifico)
hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

-- Variabili d'ambiente
hl.env("XCURSOR_SIZE", "18")
hl.env("HYPRCURSOR_SIZE", "18")

-- Permessi (richiedono riavvio di Hyprland, non si applicano al volo)
hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
