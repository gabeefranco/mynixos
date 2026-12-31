import Quickshell
import QtQuick
import qs

// Only shows occupied workspaces and the active one, sorted by name.
// The active one is wider.
Item {
    id: root

    required property string output

    height: parent?.height ?? 0
    implicitWidth: row.implicitWidth + 6

    Chip {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
    }

    Row {
        id: row

        x: 3
        height: parent.height
        spacing: 2

        Repeater {
            // the model is just the ids: ScriptModel keeps the items alive across
            // updates, so the animations work
            model: ScriptModel {
                values: Niri.workspaces
                    .filter(ws => ws.output === root.output && (ws.active_window_id !== null || ws.is_active))
                    .sort((a, b) => String(a.name ?? a.idx).localeCompare(String(b.name ?? b.idx)))
                    .map(ws => ws.id)
            }

            MouseArea {
                id: button

                required property int modelData
                readonly property var workspace: Niri.workspaces.find(ws => ws.id === modelData) ?? null
                readonly property bool active: workspace?.is_active ?? false
                readonly property bool urgent: workspace?.is_urgent ?? false

                height: row.height
                implicitWidth: active ? 32 : 22
                hoverEnabled: true
                onClicked: Niri.focus(workspace)

                Behavior on implicitWidth {
                    NumberAnimation { duration: Theme.animation; easing.type: Easing.OutCubic }
                }

                Chip {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 18
                    color: button.active ? Theme.cyan
                        : button.urgent ? Theme.red
                        : "transparent"
                    stateColor: button.active || button.urgent ? Theme.bg : Theme.inkColor
                    hovered: button.containsMouse
                    pressed: button.pressed
                }

                Label {
                    anchors.centerIn: parent
                    text: button.workspace?.name ?? button.workspace?.idx ?? ""
                    font.bold: button.active
                    color: button.active || button.urgent ? Theme.bg
                        : button.workspace?.active_window_id === null ? Theme.comment
                        : Theme.inkColor
                }
            }
        }
    }
}
