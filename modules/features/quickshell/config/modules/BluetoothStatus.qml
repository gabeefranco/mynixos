import Quickshell.Bluetooth
import QtQuick
import qs

// Icon + number of connected devices (laptop only).
Module {
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property int connected: adapter?.devices.values.filter(d => d.connected).length ?? 0

    visible: Host.laptop
    popout: "bluetooth"
    accent: adapter?.enabled ? Theme.blue : Theme.comment
    icon: !adapter?.enabled ? "\u{f00b2}" : connected > 0 ? "\u{f00b1}" : "\u{f00af}"
    text: connected > 0 ? String(connected) : ""
}
