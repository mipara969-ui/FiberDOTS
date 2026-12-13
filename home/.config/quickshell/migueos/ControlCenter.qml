import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root

    Theme { id: theme }

    property bool opened: false

    property var status: ({
        wifi: false,
        bluetooth: false,
        dnd: false,
        volume: 50,
        muted: false,
        brightness: 50,
        battery: "--",
        profile: ""
    })

    property string engine:
        Quickshell.env("HOME") + "/.local/bin/migue-control"

    function execute(action, value) {
        Quickshell.execDetached([
            engine, action, String(value || "")
        ])
    }

    anchors {
        top: true
        right: true
    }

    margins {
        top: 45
        right: 14
    }

    implicitWidth: 350
    implicitHeight: 420

    visible: opened || panel.opacity > 0.01
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    focusable: false

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "migue-control"

    IpcHandler {
        target: "controlCenter"

        function toggle(): void {
            root.opened = !root.opened
        }

        function close(): void {
            root.opened = false
        }
    }

    Process {
        id: reader
        command: [root.engine, "status"]

        stdout: SplitParser {
            onRead: function(data) {
                try {
                    root.status = JSON.parse(data)
                } catch (error) {}
            }
        }
    }

    onOpenedChanged: {
        if (opened && !reader.running)
            reader.running = true
    }

    Timer {
        interval: 2500
        running: root.opened
        repeat: true

        onTriggered: {
            if (!reader.running
                && !volumeSlider.pressed
                && !brightnessSlider.pressed)
                reader.running = true
        }
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        radius: 20

        opacity: root.opened ? 1 : 0
        enabled: root.opened

        transform: Translate {
            y: root.opened ? 0 : -14

            Behavior on y {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutCubic
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 220
                easing.type: Easing.InOutQuad
            }
        }

        color: Qt.rgba(
            theme.background.r,
            theme.background.g,
            theme.background.b,
            0.78
        )

        border.width: 1
        border.color: theme.border

        Column {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            Row {
                width: parent.width
                height: 42

                Column {
                    width: parent.width - 75
                    spacing: 4

                    Text {
                        text: "Control Center"
                        color: theme.foreground
                        font.family: theme.font
                        font.pixelSize: 21
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: "FiberDOTS"
                        color: theme.secondary
                        font.family: theme.font
                        font.pixelSize: 11
                    }
                }

                Text {
                    width: 48
                    text: root.status.battery
                    color: theme.accent
                    font.pixelSize: 13
                }

                Text {
                    text: "×"
                    color: theme.foreground
                    font.pixelSize: 24

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.opened = false
                    }
                }
            }

            Grid {
                width: parent.width
                columns: 2
                spacing: 8

                Tile {
                    label: "Wi-Fi"
                    glyph: "󰖩"
                    active: root.status.wifi
                    subtitle: active ? "Activado" : "Desactivado"

                    onClicked: root.execute(
                        "wifi", active ? "off" : "on"
                    )
                }

                Tile {
                    label: "Bluetooth"
                    glyph: "󰂯"
                    active: root.status.bluetooth
                    subtitle: active ? "Activado" : "Desactivado"

                    onClicked: root.execute(
                        "bluetooth", active ? "off" : "on"
                    )
                }

                Tile {
                    label: "No molestar"
                    glyph: "󰂛"
                    active: root.status.dnd
                    subtitle: active ? "Activado" : "Desactivado"

                    onClicked: root.execute("dnd")
                }

                Tile {
                    label: "Energía"
                    glyph: "󰓅"
                    active: root.status.profile === "power-saver"

                    subtitle: active ? "Ahorro"
                        : root.status.profile === "performance"
                        ? "Rendimiento" : "Equilibrado"

                    onClicked: {
        root.opened = false
        Quickshell.execDetached([
            Quickshell.env("HOME") +
            "/.local/bin/migue-performance"
        ])
    }
                }
            }

            Row {
                width: parent.width
                height: 35
                spacing: 10

                Text {
                    width: 25
                    anchors.verticalCenter: parent.verticalCenter

                    text: root.status.muted ? "󰝟" : "󰕾"
                    color: theme.foreground
                    font.family: theme.icons
                    font.pixelSize: 21

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.execute("mute")
                    }
                }

                GlassSlider {
                    id: volumeSlider

                    width: parent.width - 85
                    value: root.status.volume

                    onPressedChanged: {
                        if (!pressed)
                            root.execute("volume", Math.round(value))
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round(volumeSlider.value) + "%"
                    color: theme.foreground
                    font.pixelSize: 12
                }
            }

            Row {
                width: parent.width
                height: 35
                spacing: 10

                Text {
                    width: 25
                    anchors.verticalCenter: parent.verticalCenter
                    text: "󰃠"
                    color: theme.foreground
                    font.family: theme.icons
                    font.pixelSize: 21
                }

                GlassSlider {
                    id: brightnessSlider

                    width: parent.width - 85
                    from: 5
                    value: root.status.brightness

                    onPressedChanged: {
                        if (!pressed)
                            root.execute("brightness", Math.round(value))
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round(brightnessSlider.value) + "%"
                    color: theme.foreground
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: theme.border
            }

            Row {
                width: parent.width
                spacing: 8

                QuickButton {
                    glyph: "󰖩"
                    onClicked: {
                        root.opened = false
                        Quickshell.execDetached(["nm-connection-editor"])
                    }
                }

                QuickButton {
                    glyph: "󰂯"
                    onClicked: {
                        root.opened = false
                        Quickshell.execDetached(["blueman-manager"])
                    }
                }

                QuickButton {
                    glyph: "󰌾"
                    onClicked: {
                        root.opened = false
                        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/migue-lock"])
                    }
                }

                QuickButton {
                    glyph: "󰐥"
                    onClicked: {
                        root.opened = false
                        Quickshell.execDetached([
                            "hyprctl", "dispatch",
                            "exec", "migue-powermenu"
                        ])
                    }
                }
            }
        }
    }

    component Tile: Rectangle {
        id: tile

        property string label: ""
        property string glyph: ""
        property string subtitle: ""
        property bool active: false

        signal clicked()

        width: 152
        height: 82
        radius: 14

        color: active
            ? Qt.rgba(theme.accent.r, theme.accent.g,
                      theme.accent.b, 0.24)
            : Qt.rgba(1, 1, 1, 0.055)

        Behavior on color {
            ColorAnimation { duration: 180 }
        }

        Column {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 3

            Text {
                text: tile.glyph
                color: tile.active ? theme.accent : theme.secondary
                font.family: theme.icons
                font.pixelSize: 22
            }

            Text {
                text: tile.label
                color: theme.foreground
                font.family: theme.font
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            Text {
                text: tile.subtitle
                color: theme.secondary
                font.pixelSize: 10
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }

    component GlassSlider: Slider {
        id: control

        from: 0
        to: 100
        stepSize: 1
        height: 35

        background: Rectangle {
            x: control.leftPadding
            y: control.height / 2 - height / 2
            width: control.availableWidth
            height: 22
            radius: 11
            color: Qt.rgba(1, 1, 1, 0.10)

            Rectangle {
                width: parent.width * control.visualPosition
                height: parent.height
                radius: 11
                color: theme.accent
            }
        }

        handle: Rectangle {
            width: 0
            height: 0
            color: "transparent"
        }
    }

    component QuickButton: Rectangle {
        id: quick

        property string glyph: ""
        signal clicked()

        width: 72
        height: 36
        radius: 10

        color: mouse.containsMouse
            ? Qt.rgba(1, 1, 1, 0.12)
            : "transparent"

        Text {
            anchors.centerIn: parent
            text: quick.glyph
            color: theme.foreground
            font.family: theme.icons
            font.pixelSize: 20
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: quick.clicked()
        }
    }
}
