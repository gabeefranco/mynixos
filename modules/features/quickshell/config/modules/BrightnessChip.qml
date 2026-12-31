import QtQuick
import qs

// Brightness (laptop only). Click: slider, scroll: ±5%.
Module {
    visible: Host.laptop
    popout: "brightness"
    accent: Theme.orange
    icon: "\u{f00df}"
    // on the desktop the singleton is never even created
    text: Host.laptop ? `${Brightness.percent}%` : ""

    onWheel: wheel => Brightness.set(Brightness.percent + (wheel.angleDelta.y > 0 ? 5 : -5))
}
