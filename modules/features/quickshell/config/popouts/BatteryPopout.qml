import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick
import qs
import qs.modules

// UPower data, completed by the battery's uevent in /sys.
Column {
    id: root

    readonly property color accent: Theme.green
    readonly property var battery: UPower.devices.values.find(d => d.isLaptopBattery) ?? null
    property var info: ({})

    width: 300
    spacing: 4

    function duration(seconds) {
        return `${Math.floor(seconds / 3600)} h ${Math.floor(seconds % 3600 / 60)} min`;
    }

    function wh(micro) {
        return micro ? `${(micro / 1e6).toFixed(1)} Wh` : "—";
    }

    FileView {
        id: uevent
        path: root.battery ? `/sys/class/power_supply/${root.battery.nativePath}/uevent` : ""
        onLoaded: {
            const next = {};
            for (const line of text().split("\n")) {
                const [key, value] = line.split("=");
                if (value !== undefined)
                    next[key.replace("POWER_SUPPLY_", "")] = value;
            }
            root.info = next;
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: uevent.reload()
    }

    PanelHeader {
        accent: root.accent
        icon: "\u{f0079}"
        title: "Battery"

        Label {
            text: `${Math.round((root.battery?.percentage ?? 0) * 100)}%`
            color: Theme.shade(root.accent)
        }
    }

    Meter {
        width: parent.width
        accent: root.accent
        value: root.battery?.percentage ?? 0
    }

    StatRow {
        accent: root.accent
        label: "State"
        value: !root.battery ? "—"
            : ({
                [UPowerDeviceState.Charging]: "Charging",
                [UPowerDeviceState.Discharging]: "Discharging",
                [UPowerDeviceState.FullyCharged]: "Fully charged",
                [UPowerDeviceState.PendingCharge]: "Plugged in, not charging",
                [UPowerDeviceState.Empty]: "Empty"
            })[root.battery.state] ?? UPowerDeviceState.toString(root.battery.state)
    }
    StatRow {
        visible: (root.battery?.timeToEmpty ?? 0) > 0
        accent: root.accent
        label: "Time remaining"
        value: root.duration(root.battery?.timeToEmpty ?? 0)
    }
    StatRow {
        visible: (root.battery?.timeToFull ?? 0) > 0
        accent: root.accent
        label: "Time to full"
        value: root.duration(root.battery?.timeToFull ?? 0)
    }
    StatRow {
        accent: root.accent
        label: "Power draw"
        value: `${Math.abs(root.battery?.changeRate ?? 0).toFixed(1)} W`
    }
    StatRow {
        accent: root.accent
        label: "Energy"
        value: `${(root.battery?.energy ?? 0).toFixed(1)} / ${(root.battery?.energyCapacity ?? 0).toFixed(1)} Wh`
    }
    StatRow { accent: root.accent; label: "Design capacity"; value: root.wh(root.info.ENERGY_FULL_DESIGN) }
    StatRow {
        accent: root.accent
        label: "Health"
        value: root.info.ENERGY_FULL_DESIGN
            ? `${Math.round(100 * root.info.ENERGY_FULL / root.info.ENERGY_FULL_DESIGN)}%` : "—"
    }
    StatRow { accent: root.accent; label: "Cycles"; value: root.info.CYCLE_COUNT ?? "—" }
    StatRow {
        accent: root.accent
        label: "Voltage"
        value: root.info.VOLTAGE_NOW ? `${(root.info.VOLTAGE_NOW / 1e6).toFixed(2)} V` : "—"
    }
    StatRow {
        accent: root.accent
        label: "Model"
        value: [root.info.MANUFACTURER, root.info.MODEL_NAME, root.info.TECHNOLOGY].filter(v => v).join(" ")
    }
}
