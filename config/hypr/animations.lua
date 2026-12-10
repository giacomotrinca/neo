-- ============================================================
--  BRACIA · animations.lua — curve bezier/spring e animazioni.
--  https://wiki.hypr.land/configuring/core/animations/
-- ============================================================

-- Curve bezier
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("overshoot",      { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.1}   } })

-- Curve a molla (fisica) — Hyprland 0.55+
hl.curve("springSnappy", { type = "spring", mass = 1, stiffness = 300, dampening = 25 })
hl.curve("springBouncy", { type = "spring", mass = 1, stiffness = 200, dampening = 10 })
hl.curve("springSmooth", { type = "spring", mass = 1, stiffness = 150, dampening = 30 })

-- Animazioni
hl.animation({ leaf = "global",        enabled = true,  speed = 8,    bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 6,    bezier = "easeOutQuint" })
hl.animation({ leaf = "borderangle",   enabled = false })
hl.animation({ leaf = "windows",       enabled = true,  speed = 5,    spring = "springSmooth" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4,    spring = "springSnappy",  style = "popin 80%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 3,    spring = "springSnappy",  style = "slide" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 2,    bezier = "easeOutQuint" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.5,  bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3,    bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 4,    bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 2,    bezier = "linear",       style = "slide" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.5,  bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.5,  bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 4,    spring = "springSmooth", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 3,    spring = "springSnappy", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 3,    spring = "springSnappy", style = "slide" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 6,    bezier = "quick" })
