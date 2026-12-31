import QtQuick
import qs

// Slider from 0 to 1. While dragging, shows the mouse position.
MouseArea {
    id: slider

    property color accent
    property real value: 0
    property real step: 0.05
    property real dragged: 0
    readonly property real shown: Math.max(0, Math.min(1, pressed ? dragged : value))

    signal moved(real value)  // while dragging
    signal committed(real value)  // on release

    implicitHeight: 18
    preventStealing: true

    function at(x) {
        return Math.max(0, Math.min(1, (x - 7) / (width - 14)));
    }

    onPressed: mouse => {
        dragged = at(mouse.x);
        moved(dragged);
    }
    onPositionChanged: mouse => {
        if (pressed) {
            dragged = at(mouse.x);
            moved(dragged);
        }
    }
    onReleased: committed(dragged)
    onWheel: wheel => {
        const next = Math.max(0, Math.min(1, value + (wheel.angleDelta.y > 0 ? step : -step)));
        moved(next);
        committed(next);
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: 3
        color: Qt.alpha(slider.accent, 0.22)

        Rectangle {
            width: 7 + slider.shown * (slider.width - 14)
            height: parent.height
            radius: parent.radius
            color: slider.accent
        }
    }

    Rectangle {
        x: slider.shown * (slider.width - width)
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: Theme.radius
        color: slider.accent
    }
}
