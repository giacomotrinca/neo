-- ============================================================
--  BRACIA — Hyprland 0.57 · configurazione modulare
--  "workstation a punto critico"
--
--  Entrypoint: carica i moduli in ordine logico.
--  I colori vivono in ~/.config/theme/palette.toml
--  e vengono rigenerati con:  python3 ~/.config/theme/generate.py
-- ============================================================

require("colors")      -- generato da generate.py (accent, rgba, gradienti)
require("options")     -- generali · decoration · layout · input · env · permessi
require("monitors")    -- output e scala
require("animations")  -- curve bezier/spring + animazioni
require("autostart")   -- processi all'avvio
require("binds")       -- scorciatoie da tastiera/mouse
require("rules")       -- window rules + layer rules
require("openrgb")     -- profili RGB (OpenRGB)
