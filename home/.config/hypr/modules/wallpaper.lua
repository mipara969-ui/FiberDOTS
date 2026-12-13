hl.bind(
    "SUPER + W",
    hl.dsp.exec_cmd(
        os.getenv("HOME") .. "/.local/bin/migue-gallery"
    )
)
