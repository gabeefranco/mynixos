import QtQuick

// Progress bar from 0 to 1.
Rectangle {
    id: meter

    property color accent
    property real value: 0

    implicitHeight: 6
    radius: 3
    color: Qt.alpha(accent, 0.22)

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, meter.value))
        height: parent.height
        radius: parent.radius
        color: meter.accent

        Behavior on width { NumberAnimation { duration: 200 } }
    }
}
