import QtQuick
import qs

// MPRIS player. Click: details, middle: previous, right: next.
Module {
    id: root

    readonly property var player: Player.current

    property real room: 300  // width the bar has left for this chip
    readonly property string full: player
        ? [player.trackArtist, player.trackTitle].filter(part => part).join(" - ")
        : ""

    visible: player !== null
    popout: "media"
    accent: Theme.magenta
    icon: player?.isPlaying ? "\u{f040a}" : "\u{f03e4}"
    // only the icon when not even a few letters fit
    maxTextWidth: Math.min(360, room - 45)
    text: maxTextWidth >= 40 ? full : ""
    tooltip: full

    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton && player.canGoPrevious)
            player.previous();
        else if (mouse.button === Qt.RightButton && player.canGoNext)
            player.next();
    }
}
