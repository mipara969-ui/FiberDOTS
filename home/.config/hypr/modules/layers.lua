hl.layer_rule({
    name = "glass-rofi",
    match = { namespace = "^rofi$" },
    blur = true,
    ignore_alpha = 0.15,
})

hl.layer_rule({
    name = "glass-notifications",
    match = { namespace = "^swaync.*$" },
    blur = true,
    ignore_alpha = 0.15,
})

hl.layer_rule({
    name = "glass-osd",
    match = { namespace = "^swayosd.*$" },
    blur = true,
    ignore_alpha = 0.15,
})
