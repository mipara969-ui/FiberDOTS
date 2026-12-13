import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    Theme { id: theme }

    anchors {
        top: true
        left: true
    }

    margins {
        top: 100
        left: 80
    }

    implicitWidth: 500
    implicitHeight: 210

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    focusable: false

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "migue-clock"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        anchors.fill: parent
        spacing: 0

        Text {
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: theme.desktopForeground

            font.family: theme.font
            font.pixelSize: 118
            font.weight: Font.Light
            font.letterSpacing: -7
        }

        Text {
            text: clock.date.toLocaleDateString(
                Qt.locale("es_VE"),
                "dddd, d 'de' MMMM"
            ).toUpperCase()

            color: theme.desktopSecondary
            font.family: theme.font
            font.pixelSize: 15
            font.letterSpacing: 3
            leftPadding: 8
        }

        Rectangle {
            width: 55
            height: 2
            radius: 1
            color: theme.desktopAccent
            opacity: 0.7
            x: 8
            y: 12
        }
    }
}
