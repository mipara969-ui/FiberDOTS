import QtQuick

Rectangle {
    id: root

    property string glyph: ""
    property bool available: true

    signal clicked()

    Theme { id: theme }

    width: 38
    height: 38
    radius: 19

    opacity: available ? 1 : 0.25

    color: mouse.containsMouse
        ? "#30bdc9a3"
        : "transparent"

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        anchors.centerIn: parent
        text: root.glyph
        color: theme.foreground
        font.family: theme.icons
        font.pixelSize: 21
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.available
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
