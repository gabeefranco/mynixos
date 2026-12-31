import Quickshell
import QtQuick
import qs

// Log out, restart and shut down need a second click to confirm.
Column {
    id: root

    readonly property color accent: Theme.red
    property string armed: ""

    width: 220
    spacing: 6

    PanelHeader {
        accent: root.accent
        icon: "\u{f0425}"
        title: "Power"
    }

    Repeater {
        model: [
            { key: "suspend", icon: "\u{f04b2}", label: "Suspend", confirm: false,
              command: ["systemctl", "suspend"] },
            { key: "logout", icon: "\u{f0343}", label: "Log out", confirm: true,
              command: Quickshell.env("NIRI_SOCKET")
                  ? ["niri", "msg", "action", "quit", "--skip-confirmation"]
                  : ["mmsg", "dispatch", "quit"] },
            { key: "reboot", icon: "\u{f0709}", label: "Restart", confirm: true,
              command: ["systemctl", "reboot"] },
            { key: "poweroff", icon: "\u{f0425}", label: "Shut down", confirm: true,
              command: ["systemctl", "poweroff"] }
        ]

        PanelButton {
            required property var modelData

            width: root.width
            implicitHeight: 30
            accent: root.accent
            filled: root.armed === modelData.key
            icon: modelData.icon
            text: filled ? "Click to confirm" : modelData.label
            onClicked: {
                if (modelData.confirm && !filled) {
                    root.armed = modelData.key;
                    return;
                }
                Popouts.close();
                Quickshell.execDetached(modelData.command);
            }
        }
    }
}
