import QtQuick
import qs
import qs.modules

// "label ........ value"
Item {
    id: row

    property color accent
    property string label: ""
    property string value: ""

    width: parent?.width ?? 0
    height: 18

    Label {
        id: name
        anchors.verticalCenter: parent.verticalCenter
        text: row.label
        color: row.accent
    }

    Label {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, row.width - name.width - 10)
        elide: Text.ElideRight
        text: row.value
        color: Theme.shade(row.accent)
    }
}
