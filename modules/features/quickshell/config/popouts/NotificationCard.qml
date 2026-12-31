import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import QtQuick
import qs
import qs.modules

// One notification, used both by the popups and by the history menu.
MouseArea {
    id: card

    required property var notification
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property color accent: critical ? Theme.red : Theme.blue
    readonly property var actions: notification?.actions ?? []
    readonly property var defaultAction: actions.find(a => a.identifier === "default") ?? null
    readonly property string picture: iconSource(notification?.image || notification?.appIcon || "")

    // empty when the icon theme doesn't have it, instead of a checkerboard
    function iconSource(icon) {
        if (icon.startsWith("image://icon/"))
            icon = icon.slice("image://icon/".length);
        if (icon === "" || icon.startsWith("/") || icon.includes("://"))
            return icon;
        return Quickshell.iconPath(icon, true);
    }

    implicitHeight: content.height + 16
    hoverEnabled: true
    onClicked: {
        if (defaultAction)
            defaultAction.invoke();
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Qt.alpha(card.accent, card.containsMouse ? 0.18 : 0.11)
    }

    Row {
        id: content

        x: 8
        y: 8
        width: parent.width - 16
        spacing: 8

        IconImage {
            id: image
            visible: card.picture !== ""
            implicitSize: 36
            source: card.picture
        }

        Column {
            width: parent.width - (image.visible ? image.width + 8 : 0)
            spacing: 3

            Item {
                width: parent.width
                height: 18

                Label {
                    width: parent.width - 70
                    elide: Text.ElideRight
                    text: {
                        const time = Notifications.times[card.notification?.id];
                        const app = card.notification?.appName || "Notification";
                        return time ? `${app} · ${Qt.formatTime(time, "HH:mm")}` : app;
                    }
                    color: Theme.shade(card.accent)
                }

                PanelButton {
                    anchors.right: parent.right
                    implicitWidth: 22
                    implicitHeight: 18
                    accent: card.accent
                    icon: "\u{f0156}"
                    onClicked: card.notification.dismiss()
                }
            }

            Label {
                visible: text !== ""
                width: parent.width
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                text: card.notification?.summary ?? ""
                color: card.accent
                font.bold: true
            }

            Label {
                visible: text !== ""
                width: parent.width
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                text: (card.notification?.body ?? "").replace(/\n/g, "<br>")
                textFormat: Text.StyledText
                color: Theme.shade(card.accent)
            }

            Flow {
                visible: card.actions.some(a => a !== card.defaultAction)
                width: parent.width
                topPadding: 3
                spacing: 6

                Repeater {
                    model: card.actions.filter(a => a !== card.defaultAction)

                    PanelButton {
                        required property var modelData

                        accent: card.accent
                        text: modelData.text
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
    }
}
