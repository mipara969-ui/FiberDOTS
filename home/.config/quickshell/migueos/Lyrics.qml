import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root

    Theme { id: theme }

    property var player: null
    property var lyrics: []
    property int currentIndex: -1
    property string requestedKey: ""

    property string trackKey: player
        ? player.trackArtist + "|" + player.trackTitle
        : ""

    anchors {
        right: true
        top: true
    }

    margins {
        right: 40
        top: 265
    }

    implicitWidth: 480
    implicitHeight: 220

    color: "transparent"
    focusable: false
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "migue-lyrics"

    visible: lyrics.length > 0
        && player !== null
        && player.isPlaying

    onTrackKeyChanged: {
        lyrics = []
        currentIndex = -1
        requestedKey = ""
    }

    Process {
        id: fetcher

        stdout: SplitParser {
            onRead: function(data) {
                try {
                    if (root.requestedKey === root.trackKey)
                        root.lyrics = JSON.parse(data)
                } catch (error) {
                    root.lyrics = []
                }
            }
        }
    }

    Timer {
        interval: 350
        running: true
        repeat: true

        onTriggered: {
            if (!root.player)
                return

            if (root.trackKey !== root.requestedKey
                && !fetcher.running
                && root.player.trackTitle) {

                root.requestedKey = root.trackKey

                fetcher.command = [
                    Quickshell.env("HOME")
                        + "/.local/bin/migue-lyrics",
                    root.player.trackTitle,
                    root.player.trackArtist || ""
                ]

                fetcher.running = true
            }

            if (root.lyrics.length === 0)
                return

            const position = root.player.position
            let index = -1

            for (let i = 0; i < root.lyrics.length; i++) {
                if (root.lyrics[i].time <= position)
                    index = i
                else
                    break
            }

            root.currentIndex = index
        }
    }


    Item {
        anchors.fill: parent
        clip: true

        Text {
            anchors.top: parent.top
            anchors.topMargin: 8
            anchors.horizontalCenter: parent.horizontalCenter

            text: "LIVE LYRICS"
            color: theme.desktopSecondary
            font.family: theme.font
            font.pixelSize: 10
            font.letterSpacing: 4
            opacity: 0.7
        }

        Item {
            id: viewport

            anchors.top: parent.top
            anchors.topMargin: 32
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right

            clip: true

            ListView {
                id: lyricList

                anchors.fill: parent
                model: root.lyrics

                interactive: false
                clip: true
                spacing: 4

                currentIndex: root.currentIndex

                highlightRangeMode: ListView.StrictlyEnforceRange

                preferredHighlightBegin: height / 2 - 30
                preferredHighlightEnd: height / 2 + 30

                highlightMoveDuration: 350
                highlightMoveVelocity: -1

                delegate: Item {
                    id: line

                    required property int index
                    required property var modelData

                    property bool active:
                        index === root.currentIndex

                    property int distance:
                        Math.abs(index - root.currentIndex)

                    width: lyricList.width
                    height: Math.max(52, verse.implicitHeight + 14)

                    opacity: active ? 1.0
                        : distance === 1 ? 0.35
                        : distance === 2 ? 0.12 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 350
                            easing.type: Easing.InOutCubic
                        }
                    }

                    Text {
                        id: verse

                        anchors.centerIn: parent
                        width: parent.width - 24

                        text: line.modelData.text

                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap

                        color: theme.desktopForeground

                        font.family: theme.font
                        font.pixelSize: 21
                        font.weight: Font.Medium

                        scale: line.active ? 1.0 : 0.80

                        Behavior on scale {
                            NumberAnimation {
                                duration: 350
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }
        }
    }
}
