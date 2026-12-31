import Quickshell.Services.Mpris
import Quickshell.Widgets
import QtQuick
import qs
import qs.modules

// Cover, track, position and controls of the MPRIS player.
Column {
    id: root

    readonly property color accent: Theme.magenta
    readonly property var player: Player.current
    readonly property bool hasLength: (player?.lengthSupported ?? false) && player.length > 0

    width: 300
    spacing: 8

    function time(seconds) {
        const s = Math.max(0, Math.floor(seconds));
        const h = Math.floor(s / 3600);
        const m = Math.floor(s % 3600 / 60);
        const rest = String(s % 60).padStart(2, "0");
        return h ? `${h}:${String(m).padStart(2, "0")}:${rest}` : `${m}:${rest}`;
    }

    // position isn't reactive: the update has to be requested
    Timer {
        interval: 1000
        running: root.player?.isPlaying ?? false
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    Label {
        visible: !root.player
        text: "Nothing playing"
        color: root.accent
    }

    ClippingRectangle {
        visible: root.player !== null
        width: parent.width
        height: 170
        radius: Theme.radius
        color: Qt.alpha(root.accent, 0.13)

        Icon {
            anchors.centerIn: parent
            visible: art.status !== Image.Ready
            text: "\u{f075a}"
            color: root.accent
            font.pixelSize: 48
        }

        Image {
            id: art
            anchors.fill: parent
            source: root.player?.trackArtUrl ?? ""
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }
    }

    Label {
        width: parent.width
        elide: Text.ElideRight
        visible: text !== ""
        text: root.player?.trackTitle ?? ""
        color: root.accent
        font.bold: true
    }

    Label {
        width: parent.width
        elide: Text.ElideRight
        visible: text !== ""
        text: [root.player?.trackArtist, root.player?.trackAlbum].filter(v => v).join(" · ")
        color: Theme.shade(root.accent)
    }

    PanelSlider {
        id: seek

        visible: root.hasLength
        width: parent.width
        accent: root.accent
        enabled: (root.player?.canSeek ?? false) && root.player.positionSupported
        value: root.hasLength ? root.player.position / root.player.length : 0
        step: root.hasLength ? 5 / root.player.length : 0
        // only seek on release, so dragging doesn't stall the player
        onCommitted: value => root.player.position = value * root.player.length
    }

    Item {
        visible: root.hasLength
        width: parent.width
        height: 16

        Label {
            text: root.hasLength ? root.time(seek.pressed ? seek.shown * root.player.length : root.player.position) : ""
            color: Theme.shade(root.accent)
        }
        Label {
            anchors.right: parent.right
            text: root.hasLength ? root.time(root.player.length) : ""
            color: Theme.shade(root.accent)
        }
    }

    Row {
        visible: root.player !== null
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 10

        PanelButton {
            accent: root.accent
            implicitWidth: 44
            implicitHeight: 32
            icon: "\u{f04ae}"
            enabled: root.player?.canGoPrevious ?? false
            onClicked: root.player.previous()
        }
        PanelButton {
            accent: root.accent
            implicitWidth: 56
            implicitHeight: 32
            filled: true
            icon: root.player?.isPlaying ? "\u{f03e4}" : "\u{f040a}"
            enabled: root.player?.canTogglePlaying ?? false
            onClicked: root.player.togglePlaying()
        }
        PanelButton {
            accent: root.accent
            implicitWidth: 44
            implicitHeight: 32
            icon: "\u{f04ad}"
            enabled: root.player?.canGoNext ?? false
            onClicked: root.player.next()
        }
    }
}
