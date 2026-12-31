import Quickshell.Bluetooth
import QtQuick
import qs
import qs.modules

// Power on/off, scan and connect devices.
Column {
    id: root

    readonly property color accent: Theme.blue
    readonly property var adapter: Bluetooth.defaultAdapter
    property bool startedScan: false
    property var pairingDevice: null

    // connected, then paired, then discovered ones that have a name
    readonly property var devices: (adapter?.devices.values ?? [])
        .filter(d => d.paired || d.connected || (d.deviceName !== "" && d.deviceName !== d.address))
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))

    width: 300
    spacing: 8

    // don't leave the adapter scanning after the menu closes
    Component.onDestruction: {
        if (startedScan && adapter?.discovering)
            adapter.discovering = false;
    }

    function activate(device) {
        if (device.connected) {
            device.disconnect();
        } else if (device.paired) {
            device.connect();
        } else {
            pairingDevice = device;
            device.pair();
        }
    }

    Connections {
        target: root.pairingDevice

        function onPairedChanged() {
            if (root.pairingDevice?.paired) {
                root.pairingDevice.trusted = true;
                root.pairingDevice.connect();
            }
        }
    }

    PanelHeader {
        accent: root.accent
        icon: "\u{f00af}"
        title: "Bluetooth"

        PanelButton {
            accent: root.accent
            visible: root.adapter?.enabled ?? false
            filled: root.adapter?.discovering ?? false
            text: filled ? "Scanning" : "Scan"
            onClicked: {
                root.startedScan = !root.adapter.discovering;
                root.adapter.discovering = root.startedScan;
            }
        }

        PanelButton {
            accent: root.accent
            enabled: root.adapter !== null
            filled: root.adapter?.enabled ?? false
            text: filled ? "On" : "Off"
            onClicked: root.adapter.enabled = !root.adapter.enabled
        }
    }

    Label {
        visible: !(root.adapter?.enabled) || root.devices.length === 0
        text: !root.adapter ? "No adapter"
            : !root.adapter.enabled ? "Bluetooth is off"
            : "No devices"
        color: Theme.shade(root.accent)
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 260)
        visible: root.adapter?.enabled ?? false
        clip: true
        spacing: 4
        boundsBehavior: Flickable.StopAtBounds
        model: root.devices

        delegate: Item {
            id: entry

            required property var modelData
            readonly property string status: modelData.pairing ? "Pairing…"
                : modelData.state === BluetoothDeviceState.Connecting ? "Connecting…"
                : modelData.state === BluetoothDeviceState.Disconnecting ? "Disconnecting…"
                : modelData.connected ? "Connected" + (modelData.batteryAvailable ? ` · ${Math.round(modelData.battery * 100)}%` : "")
                : modelData.paired ? "Paired" : "New"

            width: ListView.view.width
            height: 42

            PanelButton {
                width: parent.width - (forget.visible ? forget.width + 4 : 0)
                height: parent.height
                accent: root.accent
                onClicked: root.activate(entry.modelData)

                Column {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter

                    Label {
                        width: entry.width - 56
                        elide: Text.ElideRight
                        text: entry.modelData.name
                        color: root.accent
                        font.bold: entry.modelData.connected
                    }
                    Label {
                        text: entry.status
                        color: Theme.shade(root.accent)
                    }
                }
            }

            PanelButton {
                id: forget
                visible: entry.modelData.paired
                anchors.right: parent.right
                height: parent.height
                accent: root.accent
                icon: "\u{f09e7}"
                onClicked: entry.modelData.forget()
            }
        }
    }
}
