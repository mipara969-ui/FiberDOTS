import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root

    Theme { id: theme }

    property bool playing: false
    property var amplitudes: Array(48).fill(0)

    anchors {
        bottom: true
        left: true
    }

    margins {
        bottom: 18
        left: 80
    }

    implicitWidth: 450
    implicitHeight: 40

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    focusable: false

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "migue-cava"

    visible: playing

    onPlayingChanged: {
        if (!playing)
            amplitudes = Array(48).fill(0)
    }

    Process {
        id: cava

        command: [
            "cava",
            "-p",
            Quickshell.env("HOME")
                + "/.config/cava/migueos.conf"
        ]

        running: root.playing

        stdout: SplitParser {
            onRead: function(data) {
                const values = data.trim()
                    .split(";")
                    .filter(v => v.length > 0)
                    .map(v => Math.max(
                        0, Math.min(100, Number(v) || 0)
                    ))

                if (values.length === 48)
                    root.amplitudes = values
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom

        spacing: 4

        Repeater {
            model: 48

            Rectangle {
                required property int index

                width: 5
                height: Math.max(
                    2,
                    (root.amplitudes[index] || 0) * 0.38
                )

                anchors.bottom: parent.bottom

                radius: 2.5
                color: theme.desktopAccent
                opacity: 0.80

                Behavior on height {
                    NumberAnimation {
                        duration: 40
                        easing.type: Easing.OutQuad
                    }
                }
            }
        }
    }
}
