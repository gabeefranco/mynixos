import QtQuick
import qs

// Chip background, with the Material state layer (hover/pressed).
Rectangle {
    property color stateColor: Theme.inkColor
    property bool hovered: false
    property bool pressed: false

    height: Theme.chipHeight
    radius: Theme.radius
    color: Theme.surface

    Behavior on color { ColorAnimation { duration: Theme.animation } }

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: parent.stateColor
        opacity: parent.pressed ? 0.14 : parent.hovered ? 0.08 : 0

        Behavior on opacity { NumberAnimation { duration: Theme.animation } }
    }
}
