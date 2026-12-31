import QtQuick
import qs
import qs.modules

// Colored block of the performance menu.
Rectangle {
    id: section

    property color accent
    property alias title: header.title
    property alias icon: header.icon
    property string summary: ""
    default property alias content: body.data

    width: parent?.width ?? 0
    height: body.height + 16
    radius: Theme.radius
    color: Qt.alpha(accent, 0.11)

    Column {
        id: body

        x: 8
        y: 8
        width: parent.width - 16
        spacing: 4

        PanelHeader {
            id: header
            accent: section.accent

            Label {
                text: section.summary
                color: Theme.shade(section.accent)
            }
        }
    }
}
