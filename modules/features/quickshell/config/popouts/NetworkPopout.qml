import Quickshell.Io
import Quickshell.Networking
import QtQuick
import qs
import qs.modules

// Connected network, nearby networks and connecting with a password.
Column {
    id: root

    readonly property color accent: Theme.cyan
    readonly property var device: Net.wifiDevice
    readonly property var current: Net.wifiNetwork
    readonly property var others: (device?.networks.values ?? [])
        .filter(n => !n.connected && n.name !== "")
        .sort((a, b) => (b.known - a.known) || (b.signalStrength - a.signalStrength))

    property var target: null  // network picked from the list
    property bool askPassword: false
    property string message: ""
    property string linkRate: ""

    width: 320
    spacing: 8

    // only scan while the menu is open
    Binding {
        when: root.device !== null
        target: root.device
        property: "scannerEnabled"
        value: true
    }
    Component.onDestruction: {
        if (device)
            device.scannerEnabled = false;
    }

    function signalIcon(strength) {
        return ["\u{f092f}", "\u{f091f}", "\u{f0922}", "\u{f0925}", "\u{f0928}"][Math.min(4, Math.floor(strength * 5))];
    }

    // connectWithPsk only works for personal WPA
    function usesPassword(network) {
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security);
    }

    function isOpen(network) {
        return network.security === WifiSecurityType.Open || network.security === WifiSecurityType.Owe;
    }

    function choose(network) {
        target = network;
        askPassword = false;
        message = "";
        if (network.known || isOpen(network)) {
            message = `Connecting to ${network.name}…`;
            network.connect();
        } else if (usesPassword(network)) {
            askPassword = true;
        } else {
            message = "This network type isn't supported here (use nmcli).";
        }
    }

    function submit() {
        if (!target || password.text.length < 8) {
            message = "The password needs at least 8 characters.";
            return;
        }
        message = `Connecting to ${target.name}…`;
        target.connectWithPsk(password.text);
        askPassword = false;
    }

    Connections {
        target: root.target

        function onConnectionFailed(reason) {
            const retry = root.usesPassword(root.target);
            root.askPassword = retry;
            root.message = reason === ConnectionFailReason.NoSecrets && retry
                ? "Password required or incorrect."
                : "Failed to connect: " + ConnectionFailReason.toString(reason);
        }

        function onConnectedChanged() {
            if (root.target?.connected) {
                root.askPassword = false;
                root.message = "";
            }
        }
    }

    // Quickshell doesn't expose the link speed
    Process {
        id: rateQuery
        running: true
        command: ["nmcli", "-t", "-f", "IN-USE,RATE", "device", "wifi", "list", "--rescan", "no"]
        stdout: StdioCollector {
            onStreamFinished: root.linkRate = text.split("\n").find(l => l.startsWith("*:"))?.slice(2) ?? ""
        }
    }
    onCurrentChanged: rateQuery.running = true

    PanelHeader {
        accent: root.accent
        icon: "\u{f05a9}"
        title: "Wi-Fi"

        PanelButton {
            accent: root.accent
            filled: Networking.wifiEnabled
            text: Networking.wifiEnabled ? "On" : "Off"
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
    }

    // current connection
    Rectangle {
        visible: Net.online
        width: parent.width
        height: details.height + 16
        radius: Theme.radius
        color: Qt.alpha(root.accent, 0.12)

        Column {
            id: details

            x: 8
            y: 8
            width: parent.width - 16
            spacing: 2

            Label {
                width: parent.width
                elide: Text.ElideRight
                text: Net.onWifi ? root.current?.name ?? "" : "Wired"
                color: root.accent
                font.bold: true
            }

            StatRow {
                visible: Net.onWifi
                accent: root.accent
                label: "Signal"
                value: `${Math.round((root.current?.signalStrength ?? 0) * 100)}%`
            }
            StatRow {
                visible: Net.onWifi && root.linkRate !== ""
                accent: root.accent
                label: "Link speed"
                value: root.linkRate
            }
            StatRow { accent: root.accent; label: "Download"; value: Net.down }
            StatRow { accent: root.accent; label: "Upload"; value: Net.up }
            StatRow { accent: root.accent; label: Net.ifname; value: Net.address }

            Row {
                visible: Net.onWifi && root.current !== null
                topPadding: 4
                spacing: 6

                PanelButton {
                    accent: root.accent
                    text: "Disconnect"
                    onClicked: root.current.disconnect()
                }
                PanelButton {
                    accent: root.accent
                    text: "Forget"
                    onClicked: root.current.forget()
                }
            }
        }
    }

    Label {
        visible: Networking.wifiEnabled
        text: root.others.length > 0 ? "Other networks" : "Searching for networks…"
        color: Theme.shade(root.accent)
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 180)
        visible: Networking.wifiEnabled
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: root.others

        delegate: PanelButton {
            id: entry

            required property var modelData

            width: ListView.view.width
            accent: root.accent
            filled: root.target === modelData && root.askPassword
            onClicked: root.choose(modelData)

            Row {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Icon {
                    text: root.signalIcon(entry.modelData.signalStrength)
                    color: entry.filled ? Theme.bg : root.accent
                }
                Label {
                    width: entry.width - 100
                    elide: Text.ElideRight
                    text: entry.modelData.name
                    color: entry.filled ? Theme.bg : Theme.shade(root.accent)
                }
                Icon {
                    text: entry.modelData.known ? "\u{f012c}" : root.isOpen(entry.modelData) ? "" : "\u{f033e}"
                    color: entry.filled ? Theme.bg : root.accent
                }
            }
        }
    }

    Label {
        visible: text !== ""
        width: parent.width
        wrapMode: Text.Wrap
        text: root.askPassword ? `Password for ${root.target?.name}` + (root.message ? ` — ${root.message}` : "") : root.message
        color: root.accent
    }

    Row {
        visible: root.askPassword
        spacing: 6

        Rectangle {
            width: root.width - connect.width - 6
            height: 26
            radius: Theme.radius
            color: "transparent"
            border.width: 1
            border.color: root.accent

            TextInput {
                id: password

                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                echoMode: TextInput.Password
                color: Theme.shade(root.accent)
                selectionColor: root.accent
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                onAccepted: root.submit()

                Connections {
                    target: root
                    function onAskPasswordChanged() {
                        password.text = "";
                        if (root.askPassword)
                            password.forceActiveFocus();
                    }
                }
            }
        }

        PanelButton {
            id: connect
            accent: root.accent
            text: "Connect"
            onClicked: root.submit()
        }
    }
}
