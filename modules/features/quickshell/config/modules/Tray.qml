import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import qs

// System tray (passive items are hidden, as in waybar).
Item {
    id: root

    readonly property var items: SystemTray.items.values.filter(i => i.status !== Status.Passive)

    visible: items.length > 0
    height: parent?.height ?? 0
    implicitWidth: row.implicitWidth + 22

    Chip {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 10

        Repeater {
            model: root.items

            MouseArea {
                id: entry

                required property var modelData

                implicitWidth: 16
                implicitHeight: 16
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton)
                        modelData.secondaryActivate();
                    else if (mouse.button === Qt.LeftButton && !modelData.onlyMenu)
                        modelData.activate();
                    else if (modelData.hasMenu)
                        menu.open();
                }
                onWheel: wheel => modelData.scroll(wheel.angleDelta.y, false)

                IconImage {
                    anchors.fill: parent
                    source: entry.modelData.icon
                    mipmap: true
                }

                QsMenuAnchor {
                    id: menu
                    menu: entry.modelData.menu
                    anchor.item: entry
                    anchor.edges: Edges.Bottom
                    anchor.gravity: Edges.Bottom
                }

                Tooltip {
                    target: entry
                    hovered: entry.containsMouse && !menu.visible
                    text: entry.modelData.tooltipTitle || entry.modelData.title
                }
            }
        }
    }
}
