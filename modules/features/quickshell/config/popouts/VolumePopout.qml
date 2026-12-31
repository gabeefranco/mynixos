import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import qs
import qs.modules

Column {
    id: root

    readonly property color accent: Theme.magenta
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real volume: sink?.audio?.volume ?? 0

    width: 280
    spacing: 10

    PwObjectTracker {
        objects: [root.sink]
    }

    PanelHeader {
        accent: root.accent
        icon: root.muted ? "\u{f0581}" : "\u{f057e}"
        title: "Volume"

        Label {
            text: `${Math.round(root.volume * 100)}%`
            color: Theme.shade(root.accent)
        }
    }

    PanelSlider {
        width: parent.width
        accent: root.muted ? Theme.comment : root.accent
        value: root.volume
        onMoved: value => {
            if (root.sink?.audio)
                root.sink.audio.volume = value;
        }
    }

    Label {
        width: parent.width
        elide: Text.ElideRight
        text: root.sink?.description || root.sink?.name || "No audio output"
        color: Theme.shade(root.accent)
    }

    Row {
        spacing: 6

        PanelButton {
            accent: root.accent
            filled: root.muted
            icon: "\u{f0581}"
            text: root.muted ? "Muted" : "Mute"
            onClicked: {
                if (root.sink?.audio)
                    root.sink.audio.muted = !root.muted;
            }
        }

        PanelButton {
            accent: root.accent
            icon: "\u{f062e}"
            text: "Mixer"
            onClicked: {
                Quickshell.execDetached(["pavucontrol"]);
                Popouts.close();
            }
        }
    }
}
