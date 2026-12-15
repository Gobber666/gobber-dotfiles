-- scrcpy: floating HUD panel. Border color and glow are inherited from your
-- global settings, so the breathing pulse keeps working.
hl.window_rule({
    name        = "scrcpy-techno",
    match       = { class = "^scrcpy$" },
    float       = true,
    center      = true,
    rounding    = 4,      -- sharp, techno corners
    border_size = 2,
    opacity     = "1.0 override 0.92 override",  -- focused / unfocused
})
