// KDE Connect state and actions, through kdeconnect.py and busctl.
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool available: false
    property var devices: []
    readonly property var connected: devices.find(d => d.paired && d.reachable) ?? null

    readonly property var families: ["Galaxy", "iPhone", "iPad", "Pixel", "Redmi", "POCO", "Xiaomi",
        "Moto", "OnePlus", "Xperia", "Zenfone", "Nothing", "Realme", "OPPO", "Huawei", "Honor", "MacBook"]

    // the recognizable part of a name: "Galaxy S24 gabe" -> "Galaxy"
    function shortName(name) {
        const family = families.find(f => new RegExp(`\\b${f}`, "i").test(name));
        if (family)
            return family;
        // otherwise the first word that isn't a possessive or a model number
        const words = name.split(/[\s_-]+/).filter(w => w);
        return words.find(w => !/['’]s$/i.test(w) && !/\d/.test(w)) ?? words[0] ?? "";
    }

    function refresh() {
        query.running = true;
    }

    // calls a method of a device or of one of its plugins
    function call(id, plugin, method, ...args) {
        const path = `/modules/kdeconnect/devices/${id}` + (plugin ? "/" + plugin : "");
        const iface = "org.kde.kdeconnect.device" + (plugin ? "." + plugin.split("/")[0] : "")
            + (plugin.startsWith("notifications/") ? ".notification" : "");
        const signature = args.length ? ["s".repeat(args.length), ...args] : [];
        Quickshell.execDetached(["busctl", "--user", "call", "org.kde.kdeconnect", path, iface, method, ...signature]);
        debounce.restart();
    }

    // looks for devices again
    function rescan() {
        Quickshell.execDetached(["busctl", "--user", "call", "org.kde.kdeconnect", "/modules/kdeconnect",
            "org.kde.kdeconnect.daemon", "forceOnNetworkChange"]);
        debounce.restart();
    }

    // zenity runs on its own so it outlives the menu
    function sendFile(id) {
        Quickshell.execDetached(["sh", "-c",
            'f=$(zenity --file-selection --title="Send to phone") && kdeconnect-cli -d "$1" --share "$f"', "sh", id]);
    }

    Process {
        id: query
        running: true
        command: ["python3", "-I", Quickshell.shellPath("kdeconnect.py")]
        stdout: StdioCollector {
            onStreamFinished: {
                const result = JSON.parse(text || "null");
                root.available = result !== null;
                root.devices = result ?? [];
            }
        }
    }

    // refresh whenever the daemon signals something
    Process {
        running: true
        command: ["gdbus", "monitor", "--session", "--dest", "org.kde.kdeconnect"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("org.kde.kdeconnect") || line.includes("PropertiesChanged"))
                    debounce.restart();
            }
        }
    }

    Timer {
        id: debounce
        interval: 500
        onTriggered: root.refresh()
    }

    // in case a signal is missed
    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }
}
