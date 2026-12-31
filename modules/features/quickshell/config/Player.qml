// The MPRIS player shown in the bar: the one playing, else the paused one.
pragma Singleton

import Quickshell
import Quickshell.Services.Mpris

Singleton {
    readonly property var current: {
        const players = Mpris.players.values;
        return players.find(p => p.isPlaying)
            ?? players.find(p => p.playbackState === MprisPlaybackState.Paused)
            ?? null;
    }
}
