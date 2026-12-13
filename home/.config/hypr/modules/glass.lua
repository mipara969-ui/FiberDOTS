hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 1,

        col = {
            active_border = "rgba(eae9c788)",
            inactive_border = "rgba(89957833)",
        },

        resize_on_border = true,
        layout = "dwindle",
    },

    decoration = {
        rounding = 12,
        rounding_power = 2,

        active_opacity = 0.75,
        inactive_opacity = 0.60,
        fullscreen_opacity = 1.0,

        shadow = {
            enabled = true,
            range = 12,
            render_power = 2,
            color = 0x44000000,
        },

        blur = {
            enabled = true,
            size = 4,
            passes = 2,
            vibrancy = 0.12,
        },
    },

    misc = {
        disable_hyprland_logo = true,
        force_default_wallpaper = 0,
    },
})
