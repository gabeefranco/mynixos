import QtQuick
import qs

// MPRIS player. Click: details, middle: previous, right: next.
Module {
    id: root

    readonly property var player: Player.current

    function shorten(text, length) {
        return text.length > length ? text.slice(0, length - 1).replace(/\s+$/, "") + "…" : text;
    }

    visible: player !== null
    popout: "media"
    accent: Theme.magenta
    icon: player?.isPlaying ? "\u{f040a}" : "\u{f03e4}"
    text: player
        ? [shorten(player.trackArtist, 20), shorten(player.trackTitle, 30)].filter(part => part).join(" - ")
        : ""

    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton && player.canGoPrevious)
            player.previous();
        else if (mouse.button === Qt.RightButton && player.canGoNext)
            player.next();
    }
}
