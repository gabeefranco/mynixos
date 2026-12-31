import Quickshell
import QtQuick
import qs

// Bar chip: icon in the accent color.
MouseArea {
    id: module

    property string icon: ""
    property string text: ""
    property string popout: ""  // menu opened by a left click
    property real maxTextWidth: 0  // cut longer text with "…"; 0 is no limit
    property color accent: Theme.inkColor
    property color fill: Theme.surface
    property color iconColor: accent
    property color textColor: accent
    property alias tooltip: tip.text
    property alias tooltipFormat: tip.textFormat
    // extra content, after the icon and the text
    default property alias content: row.data

    height: parent?.height ?? 0
    implicitWidth: row.implicitWidth + 22
    hoverEnabled: true

    onClicked: mouse => {
        if (popout !== "" && mouse.button === Qt.LeftButton)
            Popouts.toggle(popout, module);
    }

    Connections {
        target: Popouts

        function onRequested(name) {
            if (name === module.popout && module.visible
                    && module.QsWindow.window.screen === Quickshell.screens[0])
                Popouts.toggle(name, module);
        }
    }

    Chip {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        color: module.fill
        stateColor: module.accent
        hovered: module.containsMouse || (module.popout !== "" && Popouts.name === module.popout)
        pressed: module.pressed
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 6

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            text: module.icon
            color: module.iconColor
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            text: module.text
            width: module.maxTextWidth > 0 ? Math.min(implicitWidth, module.maxTextWidth) : implicitWidth
            elide: Text.ElideRight
            color: module.textColor
        }
    }

    Tooltip {
        id: tip
        target: module
        hovered: module.containsMouse && Popouts.name === ""
    }
}
