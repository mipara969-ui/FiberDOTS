hl.layer_rule({
    match = {
        namespace = "^migue-control$"
    },
    blur = true,
    ignore_alpha = 0.15
})

hl.bind(
    "SUPER + A",
    hl.dsp.exec_cmd(
        "quickshell ipc -c migueos call controlCenter toggle"
    )
)
