// Screen brightness through brightnessctl; udevadm reports outside changes
// (brightness keys).
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property int percent: 0

    function set(value) {
        percent = Math.max(1, Math.min(100, Math.round(value)));  // 0 would turn the screen off
        Quickshell.execDetached(["brightnessctl", "-q", "-c", "backlight", "set", percent + "%"]);
    }

    Process {
        id: query
        running: true
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            onStreamFinished: root.percent = parseInt(text.split(",")[3]) || 0
        }
    }

    Process {
        running: true
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        stdout: SplitParser {
            onRead: query.running = true
        }
    }
}
