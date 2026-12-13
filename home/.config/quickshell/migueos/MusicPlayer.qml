import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris

PanelWindow {
    id: root

    Theme { id: theme }

    property var player: {
        const players = Mpris.players.values
        return players.find(p => p.isPlaying)
            || players[0]
            || null
    }

    property real progress: 0

    anchors {
        bottom: true
        left: true
    }

    margins {
        bottom: 65
        left: 80
    }

    implicitWidth: 450
    implicitHeight: 155

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    focusable: false

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "migue-music"

    visible: player !== null

    Timer {
        interval: 1000
        running: root.player !== null
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            const p = root.player

            root.progress = p && p.length > 0
                ? Math.max(0, Math.min(1, p.position / p.length))
                : 0
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: theme.glass
        border.color: theme.border
        border.width: 1

        Rectangle {
            id: cover
            x: 14
            y: 14
            width: 127
            height: 127
            radius: 10
            color: "#30899578"
            clip: true

            Text {
                anchors.centerIn: parent
                text: "󰎆"
                color: theme.secondary
                font.family: theme.icons
                font.pixelSize: 45
                visible: artwork.status !== Image.Ready
            }

            Image {
                id: artwork
                anchors.fill: parent
                source: root.player
                    ? root.player.trackArtUrl
                    : ""

                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
                sourceSize.width: 256
                sourceSize.height: 256
            }
        }

        Column {
            x: 155
            y: 16
            width: parent.width - 172
            spacing: 6

            Text {
                text: "NOW PLAYING"
                color: theme.secondary
                font.family: theme.font
                font.pixelSize: 9
                font.letterSpacing: 3
            }

            Text {
                width: parent.width
                text: root.player
                    ? root.player.trackTitle || "Sin título"
                    : ""

                color: theme.foreground
                font.family: theme.font
                font.pixelSize: 17
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: root.player
                    ? root.player.trackArtist || root.player.identity
                    : ""

                color: theme.secondary
                font.family: theme.font
                font.pixelSize: 12
                elide: Text.ElideRight
            }

            Rectangle {
                width: parent.width
                height: 3
                radius: 2
                color: "#30899578"

                Rectangle {
                    width: parent.width * root.progress
                    height: parent.height
                    radius: 2
                    color: theme.accent

                    Behavior on width {
                        NumberAnimation { duration: 250 }
                    }
                }

                MouseArea {
                    anchors.fill: parent

                    enabled: root.player
                        ? root.player.canSeek
                          && root.player.positionSupported
                          && root.player.length > 0
                        : false

                    onClicked: function(mouse) {
                        root.player.position =
                            root.player.length * mouse.x / width
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 16

                MediaButton {
                    glyph: "󰒮"
                    available: root.player
                        ? root.player.canGoPrevious : false

                    onClicked: root.player.previous()
                }

                MediaButton {
                    glyph: root.player && root.player.isPlaying
                        ? "󰏤" : "󰐊"

                    available: root.player
                        ? root.player.canTogglePlaying : false

                    onClicked: root.player.togglePlaying()
                }

                MediaButton {
                    glyph: "󰒭"
                    available: root.player
                        ? root.player.canGoNext : false

                    onClicked: root.player.next()
                }
            }
        }
    }
}
