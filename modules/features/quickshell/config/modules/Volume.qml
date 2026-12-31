import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import qs

// Click: slider, middle: mute, right: pavucontrol, scroll: ±5%.
Module {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property int volume: Math.round((sink?.audio?.volume ?? 0) * 100)
    property int scrolled: 0

    popout: "volume"
    accent: muted ? Theme.comment : Theme.magenta
    icon: {
        const icons = ["\u{f057f}", "\u{f0580}", "\u{f057e}"];
        return muted ? "\u{f0581}" : icons[Math.min(2, Math.floor(volume * 3 / 100))];
    }
    text: `${volume}%`
    tooltip: sink?.nickname || sink?.description || sink?.name || ""

    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton)
            Quickshell.execDetached(["pavucontrol"]);
        else if (mouse.button === Qt.MiddleButton && sink?.audio)
            sink.audio.muted = !muted;
    }
    onWheel: wheel => {
        // touchpads send several fractions of a 120 "notch"
        scrolled += wheel.angleDelta.y;
        const steps = Math.trunc(scrolled / 120);
        if (steps === 0 || !sink?.audio)
            return;
        scrolled -= steps * 120;
        sink.audio.volume = Math.max(0, Math.min(100, volume + steps * 5)) / 100;
    }

    PwObjectTracker {
        objects: [root.sink]
    }
}
