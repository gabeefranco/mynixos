import QtQuick
import qs

// Click: history, right click: do not disturb.
Module {
    popout: "notifications"
    accent: Notifications.dnd ? Theme.comment : Theme.blue
    icon: Notifications.dnd ? "\u{f009b}" : Notifications.count > 0 ? "\u{f009a}" : "\u{f009c}"
    text: Notifications.count > 0 ? String(Notifications.count) : ""

    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton)
            Notifications.dnd = !Notifications.dnd;
    }
}
