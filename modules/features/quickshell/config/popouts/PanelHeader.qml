import QtQuick
import qs
import qs.modules

// Menu title, with room on the right for a control.
Item {
    id: root

    property color accent
    property string icon: ""
    property string title: ""
    default property alias content: extra.data

    width: parent?.width ?? 0
    height: 22

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.accent
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.title
            color: root.accent
            font.bold: true
        }
    }

    Row {
        id: extra

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
}
