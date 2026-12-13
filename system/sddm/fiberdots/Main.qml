import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    width: 1366
    height: 768
    color: "#202b34"

    property color foreground: "#e7eef2"
    property color secondary: "#a7bcc9"
    property color accent: "#a7bcc9"

    property date currentTime: new Date()
    property bool authenticating: false

    function login() {
        if (authenticating || username.text.length === 0)
            return

        authenticating = true
        message.text = "Iniciando sesión..."

        sddm.login(
            username.text,
            password.text,
            sessions.currentIndex
        )
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    Image {
        anchors.fill: parent
        source: config.background || "wallpaper"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#350e1820"
    }

    // Identidad superior

    Text {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 38

        text: "M I G U E O S   /   2 . 0"
        color: root.foreground
        font.family: "Inter"
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Reloj y fecha

    Column {
        anchors.left: parent.left
        anchors.leftMargin: 85
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Text {
            text: Qt.formatTime(root.currentTime, "HH:mm")
            color: root.foreground
            font.family: "Inter"
            font.pixelSize: 125
            font.weight: Font.Light
            font.letterSpacing: -7
        }

        Text {
            text: root.currentTime.toLocaleDateString(
                Qt.locale("es_ES"),
                "dddd, d 'de' MMMM"
            ).toUpperCase()

            color: root.foreground
            font.family: "Inter"
            font.pixelSize: 15
            font.letterSpacing: 2
        }

        Rectangle {
            width: 65
            height: 2
            radius: 1
            color: root.accent
        }
    }

    // Panel de autenticación

    Rectangle {
        id: panel

        width: 350
        height: 425
        radius: 24

        anchors.right: parent.right
        anchors.rightMargin: 85
        anchors.verticalCenter: parent.verticalCenter

        color: "#d9202b34"
        border.width: 1
        border.color: "#55a7bcc9"

        opacity: 0

        Component.onCompleted: opacity = 1

        Behavior on opacity {
            NumberAnimation {
                duration: 650
                easing.type: Easing.OutCubic
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 12

            Rectangle {
                Layout.alignment: Qt.AlignHCenter

                width: 65
                height: 65
                radius: 33
                color: "#557895a8"

                Text {
                    anchors.centerIn: parent

                    text: "󰀄"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 34
                    color: root.foreground
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter

                text: "Bienvenido"
                font.family: "Inter"
                font.pixelSize: 24
                font.weight: Font.DemiBold
                color: root.foreground
            }

            Text {
                Layout.alignment: Qt.AlignHCenter

                text: "Tu espacio. Tus reglas."
                font.family: "Inter"
                font.pixelSize: 12
                color: root.secondary
            }

            GlassInput {
                id: username

                Layout.fillWidth: true
                text: userModel.lastUser || ""
                placeholderText: "Usuario"

                onAccepted: password.forceActiveFocus()
            }

            GlassInput {
                id: password

                Layout.fillWidth: true
                placeholderText: "Contraseña"
                echoMode: TextInput.Password

                enabled: !root.authenticating
                onAccepted: root.login()

                Component.onCompleted: {
                    if (username.text.length > 0)
                        forceActiveFocus()
                    else
                        username.forceActiveFocus()
                }
            }

            ComboBox {
                id: sessions

                Layout.fillWidth: true
                Layout.preferredHeight: 38

                model: sessionModel
                textRole: "name"
                currentIndex: sessionModel.lastIndex >= 0
                    ? sessionModel.lastIndex : 0

                font.family: "Inter"
                font.pixelSize: 12

                background: Rectangle {
                    radius: 9
                    color: "#20ffffff"
                    border.color: "#30a7bcc9"
                }

                contentItem: Text {
                    leftPadding: 12
                    rightPadding: 25
                    text: sessions.displayText
                    color: root.foreground
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    font: sessions.font
                }
            }

            Button {
                id: loginButton

                Layout.fillWidth: true
                Layout.preferredHeight: 43

                text: root.authenticating
                    ? "Conectando..."
                    : "Iniciar sesión"

                enabled: !root.authenticating

                onClicked: root.login()

                background: Rectangle {
                    radius: 12

                    color: loginButton.down
                        ? "#7895a8"
                        : loginButton.hovered
                        ? "#c6d5df"
                        : root.accent

                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }
                }

                contentItem: Text {
                    text: loginButton.text
                    color: "#263844"
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Text {
                id: message

                Layout.fillWidth: true
                Layout.preferredHeight: 20

                text: ""
                color: root.secondary
                font.family: "Inter"
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            root.authenticating = false
            message.text = "Usuario o contraseña incorrectos"
            password.clear()
            password.forceActiveFocus()
        }

        function onLoginSucceeded() {
            message.text = "Bienvenido a FiberDOTS"
        }
    }

    // Identidad inferior

    Text {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 38

        text: "POWERED BY CACHYOS"
        color: root.foreground
        font.family: "Inter"
        font.pixelSize: 10
        font.letterSpacing: 2
    }

    // Controles de energía

    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 30
        spacing: 10

        PowerButton {
            glyph: "󰜉"
            visible: sddm.canReboot
            onClicked: sddm.reboot()
        }

        PowerButton {
            glyph: "󰐥"
            visible: sddm.canPowerOff
            onClicked: sddm.powerOff()
        }
    }

    component GlassInput: TextField {
        id: field

        Layout.preferredHeight: 43

        color: root.foreground
        placeholderTextColor: root.secondary
        selectionColor: "#557895a8"

        font.family: "Inter"
        font.pixelSize: 13
        leftPadding: 14
        rightPadding: 14

        background: Rectangle {
            radius: 11
            color: "#18ffffff"

            border.width: 1
            border.color: field.activeFocus
                ? root.accent
                : "#30a7bcc9"

            Behavior on border.color {
                ColorAnimation { duration: 180 }
            }
        }
    }

    component PowerButton: Rectangle {
        id: power

        property string glyph: ""
        signal clicked()

        width: 42
        height: 42
        radius: 21

        color: mouse.containsMouse
            ? "#557895a8"
            : "#88202b34"

        Text {
            anchors.centerIn: parent
            text: power.glyph
            color: root.foreground
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 20
        }

        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: power.clicked()
        }
    }
}
