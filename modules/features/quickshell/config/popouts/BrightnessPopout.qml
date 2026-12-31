import QtQuick
import qs
import qs.modules

Column {
    id: root

    readonly property color accent: Theme.orange

    width: 280
    spacing: 10

    PanelHeader {
        accent: root.accent
        icon: "\u{f00df}"
        title: "Brightness"

        Label {
            text: `${Brightness.percent}%`
            color: Theme.shade(root.accent)
        }
    }

    PanelSlider {
        width: parent.width
        accent: root.accent
        value: Brightness.percent / 100
        onMoved: value => Brightness.set(value * 100)
    }
}
