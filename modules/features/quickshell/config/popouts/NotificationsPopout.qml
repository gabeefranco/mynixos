import Quickshell
import QtQuick
import qs
import qs.modules

// Notification history.
Column {
    id: root

    readonly property color accent: Theme.blue

    width: 340
    spacing: 8

    // the history replaces whatever is popping up
    Component.onCompleted: Notifications.hideAllPopups()

    PanelHeader {
        accent: root.accent
        icon: "\u{f009a}"
        title: "Notifications"

        PanelButton {
            accent: root.accent
            filled: Notifications.dnd
            icon: "\u{f009b}"
            text: "Do not disturb"
            onClicked: Notifications.dnd = !Notifications.dnd
        }

        PanelButton {
            accent: root.accent
            enabled: Notifications.count > 0
            icon: "\u{f01b4}"
            onClicked: Notifications.clear()
        }
    }

    Label {
        visible: Notifications.count === 0
        text: "No notifications"
        color: Theme.shade(root.accent)
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 420)
        visible: Notifications.count > 0
        clip: true
        spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: Notifications.history }

        delegate: NotificationCard {
            required property var modelData

            notification: modelData
            width: ListView.view.width
        }
    }
}
