import Quickshell
import QtQuick
import qs

// Tooltip below an item, shown after the mouse rests for a moment.
PopupWindow {
    id: tooltip

    required property Item target
    property bool hovered: false
    property string text: ""
    property int textFormat: Text.PlainText
    property bool ready: false

    onHoveredChanged: {
        if (!hovered)
            ready = false;
    }

    Timer {
        interval: 500
        running: tooltip.hovered
        onTriggered: tooltip.ready = true
    }

    anchor.item: target
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    visible: ready && text !== ""
    color: "transparent"
    implicitWidth: box.width
    implicitHeight: box.height + 5

    Rectangle {
        id: box

        y: 5
        width: label.implicitWidth + 24
        height: label.implicitHeight + 18
        radius: Theme.radius
        color: Theme.surface
        border.width: 1
        border.color: Theme.comment
        opacity: tooltip.visible ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: Theme.animation } }

        Text {
            id: label

            anchors.centerIn: parent
            text: tooltip.text
            textFormat: tooltip.textFormat
            color: Theme.inkColor
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            renderType: Text.NativeRendering
        }
    }
}
