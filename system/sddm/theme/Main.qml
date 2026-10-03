import QtQuick 2.15
import QtQuick.Controls 2.15

Rectangle {
    id: root

    width: 1920
    height: 1080
    color: "#090607"

    Image {
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#55000000"
    }

    Rectangle {
        width: 390
        height: 390

        anchors.centerIn: parent

        radius: 22

        color: "#E6090607"

        border.width: 1
        border.color: "#C52C3B"

        Column {
            anchors.fill: parent
            anchors.margins: 34

            spacing: 18

            Text {
                anchors.horizontalCenter: parent.horizontalCenter

                text: "󰣇  MigueOS"

                color: "#F04A59"

                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 28
                font.bold: true
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter

                text: "Arch Linux"

                color: "#A68A88"

                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 13
            }

            Item {
                width: 1
                height: 10
            }

            TextField {
                id: username

                width: parent.width
                height: 48

                text: "miguegar"

                placeholderText: "Usuario"

                color: "#E8D5D0"

                font.family: "JetBrainsMono Nerd Font"

                background: Rectangle {
                    radius: 10
                    color: "#CC16090C"

                    border.width: username.activeFocus ? 2 : 1
                    border.color: username.activeFocus
                        ? "#F04A59"
                        : "#512229"
                }
            }

            TextField {
                id: password

                width: parent.width
                height: 48

                placeholderText: "Contraseña"

                echoMode: TextInput.Password

                color: "#E8D5D0"

                font.family: "JetBrainsMono Nerd Font"

                background: Rectangle {
                    radius: 10
                    color: "#CC16090C"

                    border.width: password.activeFocus ? 2 : 1
                    border.color: password.activeFocus
                        ? "#F04A59"
                        : "#512229"
                }

                onAccepted: loginButton.clicked()
            }

            ComboBox {
                id: session

                width: parent.width
                height: 42

                model: sessionModel
                textRole: "name"

                currentIndex: sessionModel.lastIndex

                font.family: "JetBrainsMono Nerd Font"

                background: Rectangle {
                    radius: 10
                    color: "#CC16090C"

                    border.width: 1
                    border.color: "#512229"
                }
            }

            Text {
                id: errorMessage

                anchors.horizontalCenter: parent.horizontalCenter

                text: ""

                color: "#F04A59"

                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
            }

            Button {
                id: loginButton

                width: parent.width
                height: 48

                text: "Entrar"

                font.family: "JetBrainsMono Nerd Font"
                font.bold: true

                contentItem: Text {
                    text: loginButton.text

                    color: "#FFFFFF"

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter

                    font: loginButton.font
                }

                background: Rectangle {
                    radius: 10

                    color: loginButton.hovered
                        ? "#F04A59"
                        : "#C52C3B"
                }

                onClicked: {
                    errorMessage.text = ""

                    sddm.login(
                        username.text,
                        password.text,
                        session.currentIndex
                    )
                }
            }
        }
    }

    Text {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter

        anchors.bottomMargin: 20

        text: "MigueOS • Arch Linux • Hyprland"

        color: "#A68A88"

        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 11
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            errorMessage.text = "Contraseña incorrecta"

            password.text = ""
            password.forceActiveFocus()
        }
    }

    Component.onCompleted: {
        password.forceActiveFocus()
    }
}
