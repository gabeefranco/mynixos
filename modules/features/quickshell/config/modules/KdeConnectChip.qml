import QtQuick
import qs

// The connected phone's short name. No battery here, so it can't be mistaken
// for the computer's.
Module {
    readonly property var device: KdeConnect.connected

    visible: KdeConnect.available
    popout: "kdeconnect"
    accent: device ? Theme.violet : Theme.comment
    icon: !device ? "\u{f0950}" : device.type === "tablet" ? "\u{f04f6}" : "\u{f011c}"
    text: device ? KdeConnect.shortName(device.name) : ""
}
