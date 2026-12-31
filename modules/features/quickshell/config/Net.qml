// Network state. The interface is the default route's one. Quickshell.Networking
// exposes neither IP nor traffic, so those come from iproute2 and /sys.
pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

Singleton {
    id: root

    property string ifname: ""
    property string address: ""
    property real rx: 0
    property real tx: 0
    property string down: "0B/s"
    property string up: "0B/s"

    readonly property var wifiDevice: Networking.devices.values
        .find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wifiNetwork: wifiDevice?.networks.values.find(n => n.connected) ?? null
    readonly property bool online: ifname !== ""
    readonly property bool onWifi: online && wifiDevice?.name === ifname

    function rate(bytes) {
        const units = ["B/s", "kB/s", "MB/s", "GB/s"];
        let i = 0;
        while (bytes >= 1000 && i < units.length - 1) {
            bytes /= 1000;
            i++;
        }
        return bytes.toFixed(i === 0 ? 0 : 1) + units[i];
    }

    Process {
        id: query
        running: true
        command: ["sh", "-c", `
            i=$(ip -o route show default | awk '{for (n = 1; n < NF; n++) if ($n == "dev") { print $(n + 1); exit }}')
            [ -n "$i" ] || exit 0
            a=$(ip -o -4 addr show dev "$i" | awk '{sub("/.*", "", $4); print $4; exit}')
            echo "$i \${a:--} $(cat /sys/class/net/$i/statistics/rx_bytes /sys/class/net/$i/statistics/tx_bytes | tr '\\n' ' ')"
        `]
        stdout: StdioCollector {
            onStreamFinished: {
                const [name = "", address = "", rx = 0, tx = 0] = text.trim().split(" ");
                if (name === root.ifname) {
                    const seconds = timer.interval / 1000;
                    root.down = root.rate((rx - root.rx) / seconds);
                    root.up = root.rate((tx - root.tx) / seconds);
                }
                root.ifname = name;
                root.address = address;
                root.rx = Number(rx);
                root.tx = Number(tx);
            }
        }
    }

    Timer {
        id: timer
        interval: 2000
        running: true
        repeat: true
        onTriggered: query.running = true
    }
}
