import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import QtQuick
import qs

// Notification popups in the top right corner of the focused screen.
PanelWindow {
    id: window

    required property var modelData
    property bool barShown: true
    screen: modelData

    readonly property bool focused: {
        const output = Niri.workspaces.find(ws => ws.is_focused)?.output;
        return output ? output === modelData.name : modelData === Quickshell.screens[0];
    }

    visible: focused && Notifications.popups.length > 0
    anchors {
        top: true
        right: true
    }
    margins {
        top: (barShown ? Theme.barHeight : 0) + 6
        right: 8
    }
    implicitWidth: 340
    implicitHeight: Math.max(1, column.height)
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notifications"

    Column {
        id: column

        width: parent.width
        spacing: 6

        Repeater {
            model: ScriptModel { values: window.focused ? Notifications.popups.slice(0, 4) : [] }

            Rectangle {
                id: toast

                required property var modelData

                width: column.width
                height: card.implicitHeight + 2
                radius: Theme.radius
                color: Theme.bg
                border.width: 1
                border.color: card.accent

                NotificationCard {
                    id: card

                    x: 1
                    y: 1
                    width: parent.width - 2
                    notification: toast.modelData
                }

                // critical ones stay until dismissed; hovering pauses the rest
                Timer {
                    // in ms despite what the docs say; -1 is "default", 0 is "never"
                    readonly property real timeout: toast.modelData?.expireTimeout ?? -1

                    interval: timeout > 0 ? timeout : 6000
                    running: !card.critical && timeout !== 0 && !card.containsMouse
                    onTriggered: Notifications.hidePopup(toast.modelData)
                }
            }
        }
    }
}
