// CPU and memory usage, read from /proc every 2s.
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property var previous: ({})
    property var cpu: []  // [total, core 0, core 1, ...], in %
    property var mem: ({})  // /proc/meminfo, in KiB

    readonly property real total: (mem.MemTotal ?? 0) / 1048576
    readonly property real available: (mem.MemAvailable ?? 0) / 1048576
    readonly property real used: total - available
    readonly property real cached: (mem.Cached ?? 0) / 1048576
    readonly property real swapTotal: (mem.SwapTotal ?? 0) / 1048576
    readonly property real swapUsed: swapTotal - (mem.SwapFree ?? 0) / 1048576
    readonly property int percentage: total > 0 ? Math.floor(100 * used / total) : 0

    function parseCpu(text) {
        const next = {};
        const result = [];
        for (const line of text.split("\n")) {
            if (!line.startsWith("cpu"))
                break;
            const [name, ...fields] = line.trim().split(/\s+/);
            const times = fields.slice(0, 8).map(Number);
            const all = times.reduce((a, b) => a + b, 0);
            const idle = times[3] + times[4];
            const [lastAll, lastIdle] = previous[name] ?? [0, 0];
            next[name] = [all, idle];
            result.push(all > lastAll ? Math.round(100 * (1 - (idle - lastIdle) / (all - lastAll))) : 0);
        }
        previous = next;
        cpu = result;
    }

    function parseMem(text) {
        const next = {};
        for (const line of text.split("\n")) {
            const [key, value] = line.split(":");
            if (value)
                next[key] = parseInt(value);
        }
        mem = next;
    }

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: root.parseCpu(text())
    }

    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: root.parseMem(text())
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            stat.reload();
            meminfo.reload();
        }
    }
}
