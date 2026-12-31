import Quickshell.Io
import QtQuick
import qs
import qs.modules

// One color per aspect: CPU orange, memory violet, disk cyan, GPU green,
// temperatures red, processes blue. Details are only collected while the
// menu is open.
Row {
    id: root

    readonly property color accent: Theme.violet
    property var temps: []
    property var mounts: []
    property var processes: []
    property string load: ""
    property string uptime: ""
    property real frequency: 0
    property int gpu: 0
    property int gpuMax: 0
    property var sectors: null
    property real readRate: 0
    property real writeRate: 0

    spacing: 10

    function parse(text) {
        const nextTemps = [], nextMounts = [], nextProcesses = [];
        for (const line of text.split("\n")) {
            const [kind, ...f] = line.split("|");
            if (kind === "temp")
                nextTemps.push({ name: f[0], value: Math.round(f[1] / 1000) });
            else if (kind === "mount")
                nextMounts.push({ path: f[0], size: Number(f[1]), used: Number(f[2]) });
            else if (kind === "proc")
                nextProcesses.push({ name: f[0], cpu: f[1], mem: f[2] });
            else if (kind === "load")
                load = f[0];
            else if (kind === "uptime")
                uptime = `${Math.floor(f[0] / 86400)}d ${Math.floor(f[0] % 86400 / 3600)}h ${Math.floor(f[0] % 3600 / 60)}min`;
            else if (kind === "freq")
                frequency = f[0] / 1e6;
            else if (kind === "gpu") {
                gpu = Number(f[0]);
                gpuMax = Number(f[1]);
            } else if (kind === "io") {
                const now = [Number(f[0]), Number(f[1])];
                if (sectors) {
                    readRate = (now[0] - sectors[0]) * 512 / 2;
                    writeRate = (now[1] - sectors[1]) * 512 / 2;
                }
                sectors = now;
            }
        }
        temps = nextTemps;
        mounts = nextMounts;
        processes = nextProcesses;
    }

    function gib(bytes) {
        return (bytes / 1073741824).toFixed(1);
    }

    Process {
        id: query
        running: true
        command: ["sh", "-c", `
            for h in /sys/class/hwmon/hwmon*; do
                n=$(cat $h/name)
                for t in $h/temp*_input; do
                    [ -r "$t" ] || continue
                    l=$(cat "\${t%_input}_label" 2>/dev/null)
                    echo "temp|$n \${l}|$(cat $t)"
                done
            done
            df -P -B1 -x tmpfs -x devtmpfs -x efivarfs -x overlay 2>/dev/null | awk 'NR > 1 { print "mount|" $6 "|" $2 "|" $3 }'
            ps -eo comm=,%cpu=,%mem= --sort=-%cpu | awk '$1 != "ps" { m = $NF; c = $(NF - 1); NF -= 2; print "proc|" $0 "|" c "|" m }' | head -5
            echo "load|$(cut -d' ' -f1-3 /proc/loadavg)"
            echo "uptime|$(cut -d' ' -f1 /proc/uptime)"
            echo "freq|$(cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq 2>/dev/null | awk '{ s += $1 } END { if (NR) print s / NR }')"
            for c in /sys/class/drm/card?; do
                [ -r $c/gt_act_freq_mhz ] && echo "gpu|$(cat $c/gt_act_freq_mhz)|$(cat $c/gt_max_freq_mhz)"
            done
            awk '$3 ~ /^(nvme[0-9]+n[0-9]+|sd[a-z]+|mmcblk[0-9]+)$/ { r += $6; w += $10 } END { print "io|" r "|" w }' /proc/diskstats
        `]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: query.running = true
    }

    Column {
        width: 300
        spacing: 8

        StatSection {
            accent: Theme.orange
            icon: "\u{f0ee0}"
            title: "Processor"
            summary: `${SysStats.cpu[0] ?? 0}%`

            Meter {
                width: parent.width
                accent: Theme.orange
                value: (SysStats.cpu[0] ?? 0) / 100
            }

            Repeater {
                model: Math.max(0, SysStats.cpu.length - 1)

                Row {
                    id: core

                    required property int index
                    readonly property int usage: SysStats.cpu[index + 1] ?? 0

                    spacing: 8

                    Label { width: 48; text: "Core " + core.index; color: Theme.orange }
                    Meter {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 180
                        accent: Theme.orange
                        value: core.usage / 100
                    }
                    Label { width: 36; horizontalAlignment: Text.AlignRight; text: core.usage + "%"; color: Theme.shade(Theme.orange) }
                }
            }

            StatRow { accent: Theme.orange; label: "Average frequency"; value: root.frequency.toFixed(2) + " GHz" }
            StatRow { accent: Theme.orange; label: "Load (1/5/15)"; value: root.load }
            StatRow { accent: Theme.orange; label: "Uptime"; value: root.uptime }
        }

        StatSection {
            accent: Theme.violet
            icon: "\u{f035b}"
            title: "Memory"
            summary: `${SysStats.percentage}%`

            Meter { width: parent.width; accent: Theme.violet; value: SysStats.percentage / 100 }
            StatRow { accent: Theme.violet; label: "Used"; value: `${SysStats.used.toFixed(1)} / ${SysStats.total.toFixed(1)} GiB` }
            StatRow { accent: Theme.violet; label: "Available"; value: `${SysStats.available.toFixed(1)} GiB` }
            StatRow { accent: Theme.violet; label: "Cache"; value: `${SysStats.cached.toFixed(1)} GiB` }
            StatRow { accent: Theme.violet; label: "Swap"; value: `${SysStats.swapUsed.toFixed(1)} / ${SysStats.swapTotal.toFixed(1)} GiB` }
        }
    }

    Column {
        width: 300
        spacing: 8

        StatSection {
            accent: Theme.cyan
            icon: "\u{f02ca}"
            title: "Disk"

            Repeater {
                model: root.mounts

                Column {
                    required property var modelData

                    width: parent.width
                    spacing: 2

                    StatRow {
                        accent: Theme.cyan
                        label: parent.modelData.path
                        value: `${root.gib(parent.modelData.used)} / ${root.gib(parent.modelData.size)} GiB`
                    }
                    Meter {
                        width: parent.width
                        accent: Theme.cyan
                        value: parent.modelData.used / parent.modelData.size
                    }
                }
            }

            StatRow { accent: Theme.cyan; label: "Read"; value: Net.rate(root.readRate) }
            StatRow { accent: Theme.cyan; label: "Write"; value: Net.rate(root.writeRate) }
        }

        StatSection {
            visible: root.gpuMax > 0
            accent: Theme.green
            icon: "\u{f08ae}"
            title: "GPU"
            summary: `${root.gpu} MHz`

            Meter { width: parent.width; accent: Theme.green; value: root.gpuMax ? root.gpu / root.gpuMax : 0 }
            StatRow { accent: Theme.green; label: "Max clock"; value: `${root.gpuMax} MHz` }
        }

        StatSection {
            accent: Theme.red
            icon: "\u{f050f}"
            title: "Temperatures"

            Repeater {
                model: root.temps.filter(t => !/Core \d/.test(t.name))

                StatRow {
                    required property var modelData

                    accent: Theme.red
                    label: modelData.name.trim()
                    value: modelData.value + " °C"
                }
            }
        }

        StatSection {
            accent: Theme.blue
            icon: "\u{f0279}"
            title: "Processes"
            summary: "CPU · MEM"

            Repeater {
                model: root.processes

                StatRow {
                    required property var modelData

                    accent: Theme.blue
                    label: modelData.name
                    value: `${modelData.cpu}% · ${modelData.mem}%`
                }
            }
        }
    }
}
