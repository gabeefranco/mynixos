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
            id: left

            anchors.left: parent.left
            height: parent.height
            spacing: Theme.spacing

            Workspaces { id: workspaces; output: bar.screen.name }
            Clock { id: clock }
            NotificationsChip { id: notifications }
            KdeConnectChip { id: kdeconnect }
            JobsChip { id: jobs }
            // gets what the other chips leave free, so the sides never overlap
            Media {
                room: left.parent.width - right.width - Theme.spacing
                    - [workspaces, clock, notifications, kdeconnect, jobs]
                        .reduce((sum, chip) => sum + (chip.visible ? chip.width + Theme.spacing : 0), 0)
            }
        }

        Row {
            id: right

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
