import QtQuick
import qs
import qs.modules

MouseArea {
    id: button

    property color accent
    property string icon: ""
    property string text: ""
    property bool filled: false

    implicitWidth: row.implicitWidth + 18
    implicitHeight: 26
    hoverEnabled: true
    opacity: enabled ? 1 : 0.4

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: button.filled ? button.accent
            : Qt.alpha(button.accent, button.pressed ? 0.32 : button.containsMouse ? 0.24 : 0.13)
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 6

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            text: button.icon
            color: button.filled ? Theme.bg : button.accent
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            text: button.text
            color: button.filled ? Theme.bg : Theme.shade(button.accent)
        }
    }
}
