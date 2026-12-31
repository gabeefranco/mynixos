import Quickshell
import QtQuick
import qs.modules

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: Theme.bg

    Item {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8

        Row {
            anchors.left: parent.left
            height: parent.height
            spacing: Theme.spacing

            Workspaces { output: bar.screen.name }
            Clock {}
            NotificationsChip {}
            KdeConnectChip {}
            Media {}
        }

        Row {
            anchors.right: parent.right
            height: parent.height
            spacing: Theme.spacing

            Performance {}
            Network {}
            BluetoothStatus {}
            Volume {}
            BrightnessChip {}
            Battery {}
            ThemeToggle {}
            Tray {}
            PowerButton {}
        }
    }
}
