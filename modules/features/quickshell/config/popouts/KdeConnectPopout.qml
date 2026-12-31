import QtQuick
import qs
import qs.modules

// With a device connected: stats, actions and its notifications. Without one:
// the devices nearby, to pair with.
Column {
    id: root

    readonly property color accent: Theme.violet
    readonly property var device: KdeConnect.connected
    readonly property var others: KdeConnect.devices.filter(d => d !== device)
    property var replyTo: null  // id of the notification being answered
    property string status: ""

    width: 320
    spacing: 8

    Component.onCompleted: KdeConnect.refresh()

    function act(plugin, method, message, ...args) {
        KdeConnect.call(device.id, plugin, method, ...args);
        status = message;
    }

    PanelHeader {
        accent: root.accent
        icon: "\u{f011c}"
        title: root.device?.name ?? "KDE Connect"

        PanelButton {
            accent: root.accent
            icon: "\u{f0450}"
            onClicked: KdeConnect.rescan()
        }
    }

    Column {
        visible: root.device !== null
        width: parent.width
        spacing: 8

        Rectangle {
            visible: root.device?.battery !== undefined || root.device?.strength !== undefined
            width: parent.width
            height: stats.height + 16
            radius: Theme.radius
            color: Qt.alpha(root.accent, 0.12)

            Column {
                id: stats

                x: 8
                y: 8
                width: parent.width - 16
                spacing: 4

                StatRow {
                    visible: root.device?.battery !== undefined
                    accent: root.accent
                    label: "Phone battery"
                    value: `${root.device?.battery}%` + (root.device?.charging ? " · charging" : "")
                }
                Meter {
                    visible: root.device?.battery !== undefined
                    width: parent.width
                    accent: root.accent
                    value: (root.device?.battery ?? 0) / 100
                }
                StatRow {
                    visible: root.device?.strength !== undefined
                    accent: root.accent
                    label: "Mobile signal"
                    value: `${root.device?.network} · ${root.device?.strength}/4`
                }
            }
        }

        Flow {
            width: parent.width
            spacing: 6

            PanelButton {
                accent: root.accent
                icon: "\u{f009e}"
                text: "Ring"
                onClicked: root.act("findmyphone", "ring", "Ringing the phone…")
            }
            PanelButton {
                accent: root.accent
                icon: "\u{f048a}"
                text: "Ping"
                onClicked: root.act("ping", "sendPing", "Ping sent.")
            }
            PanelButton {
                accent: root.accent
                icon: "\u{f014c}"
                text: "Send clipboard"
                onClicked: root.act("clipboard", "sendClipboard", "Clipboard sent.")
            }
            PanelButton {
                accent: root.accent
                icon: "\u{f0224}"
                text: "Send file"
                onClicked: {
                    KdeConnect.sendFile(root.device.id);
                    Popouts.close();
                }
            }
        }

        PanelInput {
            width: parent.width
            accent: root.accent
            placeholder: "Link or text to send"
            onSubmitted: text => {
                if (/^[a-z][a-z0-9+.-]*:\/\/\S+$/i.test(text))
                    root.act("share", "shareUrl", "Link sent.", text);
                else
                    root.act("share", "shareText", "Text sent.", text);
            }
        }

        // only devices that offer commands (another computer, usually)
        Column {
            visible: (root.device?.commands?.length ?? 0) > 0
            width: parent.width
            spacing: 4

            Label { text: "Commands"; color: Theme.shade(root.accent) }

            Repeater {
                model: root.device?.commands ?? []

                PanelButton {
                    required property var modelData

                    width: root.width
                    accent: root.accent
                    text: modelData.name
                    onClicked: root.act("remotecommands", "triggerCommand", "Command sent.", modelData.key)
                }
            }
        }

        Label {
            visible: text !== ""
            text: root.status
            color: Theme.shade(root.accent)
        }

        Label {
            visible: (root.device?.notifications?.length ?? 0) > 0
            text: "Phone notifications"
            color: Theme.shade(root.accent)
        }

        ListView {
            visible: count > 0
            width: parent.width
            height: Math.min(contentHeight, 220)
            clip: true
            spacing: 4
            boundsBehavior: Flickable.StopAtBounds
            model: root.device?.notifications ?? []

            delegate: Rectangle {
                id: item

                required property var modelData

                width: ListView.view.width
                height: body.height + 12
                radius: Theme.radius
                color: Qt.alpha(root.accent, 0.11)

                Column {
                    id: body

                    x: 8
                    y: 6
                    width: parent.width - 16
                    spacing: 2

                    Label {
                        width: parent.width - (item.modelData.dismissable ? 28 : 0)
                        elide: Text.ElideRight
                        text: [item.modelData.app, item.modelData.title].filter(v => v).join(" · ")
                        color: root.accent
                        font.bold: true
                    }
                    Label {
                        width: parent.width
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        text: item.modelData.text
                        color: Theme.shade(root.accent)
                    }
                    PanelButton {
                        visible: item.modelData.replyable
                        accent: root.accent
                        text: "Reply"
                        onClicked: root.replyTo = item.modelData.id
                    }
                }

                PanelButton {
                    visible: item.modelData.dismissable
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 4
                    implicitWidth: 22
                    implicitHeight: 18
                    accent: root.accent
                    icon: "\u{f0156}"
                    onClicked: KdeConnect.call(root.device.id, "notifications/" + item.modelData.id, "dismiss")
                }
            }
        }

        // outside the list, so a refresh doesn't wipe what's being typed
        PanelInput {
            visible: root.replyTo !== null
            width: parent.width
            accent: root.accent
            placeholder: "Reply"
            onSubmitted: text => {
                KdeConnect.call(root.device.id, "notifications/" + root.replyTo, "sendReply", text);
                root.replyTo = null;
                root.status = "Reply sent.";
            }
        }
    }

    Label {
        visible: root.device === null && root.others.length === 0
        width: parent.width
        wrapMode: Text.Wrap
        text: "No devices found. Open KDE Connect on the phone, on the same network."
        color: Theme.shade(root.accent)
    }

    Repeater {
        model: root.others

        Rectangle {
            id: entry

            required property var modelData

            width: root.width
            height: column.height + 12
            radius: Theme.radius
            color: Qt.alpha(root.accent, 0.11)

            Column {
                id: column

                x: 8
                y: 6
                width: parent.width - 16
                spacing: 4

                Label {
                    width: parent.width
                    elide: Text.ElideRight
                    text: entry.modelData.name
                    color: root.accent
                    font.bold: true
                }

                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    text: entry.modelData.pairRequested ? `Accept on the device. Key: ${entry.modelData.key}`
                        : entry.modelData.pairRequestedByPeer ? `Wants to pair. Key: ${entry.modelData.key}`
                        : !entry.modelData.reachable ? "Paired · offline"
                        : entry.modelData.paired ? "Paired" : "Available"
                    color: Theme.shade(root.accent)
                }

                Row {
                    spacing: 6

                    PanelButton {
                        visible: entry.modelData.reachable && !entry.modelData.paired
                            && !entry.modelData.pairRequested && !entry.modelData.pairRequestedByPeer
                        accent: root.accent
                        text: "Pair"
                        onClicked: KdeConnect.call(entry.modelData.id, "", "requestPairing")
                    }
                    PanelButton {
                        visible: entry.modelData.pairRequestedByPeer
                        accent: root.accent
                        filled: true
                        text: "Accept"
                        onClicked: KdeConnect.call(entry.modelData.id, "", "acceptPairing")
                    }
                    PanelButton {
                        visible: entry.modelData.pairRequested || entry.modelData.pairRequestedByPeer
                        accent: root.accent
                        text: "Cancel"
                        onClicked: KdeConnect.call(entry.modelData.id, "", "cancelPairing")
                    }
                    PanelButton {
                        visible: entry.modelData.paired
                        accent: root.accent
                        text: "Unpair"
                        onClicked: KdeConnect.call(entry.modelData.id, "", "unpair")
                    }
                }
            }
        }
    }

    PanelButton {
        visible: root.device !== null
        accent: root.accent
        text: "Unpair"
        onClicked: KdeConnect.call(root.device.id, "", "unpair")
    }
}
