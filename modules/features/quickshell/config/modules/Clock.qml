import Quickshell
import QtQuick
import qs

Module {
    popout: "clock"
    accent: Theme.yellow
    icon: "\u{f0954}"
    text: Qt.formatDateTime(clock.date, "HH:mm:ss · ddd, d MMM")

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
}
