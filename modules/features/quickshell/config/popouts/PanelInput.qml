import QtQuick
import qs
import qs.modules

// One-line text field with a send button.
Row {
    id: root

    property color accent
    property string placeholder: ""
    property string action: "Send"

    signal submitted(string text)

    function submit() {
        const text = input.text.trim();
        if (text === "")
            return;
        submitted(text);
        input.text = "";
    }

    spacing: 6

    Rectangle {
        width: root.width - button.width - root.spacing
        height: 26
        radius: Theme.radius
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha(root.accent, input.activeFocus ? 1 : 0.45)

        Label {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: root.placeholder
            color: Qt.alpha(root.accent, 0.6)
        }

        TextInput {
            id: input

            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            color: Theme.shade(root.accent)
            selectionColor: root.accent
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            onAccepted: root.submit()
        }
    }

    PanelButton {
        id: button
        accent: root.accent
        text: root.action
        onClicked: root.submit()
    }
}
