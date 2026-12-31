import Quickshell.Services.UPower
import QtQuick
import qs

Module {
    id: root

    readonly property var battery: UPower.devices.values.find(d => d.isLaptopBattery) ?? null
    readonly property int capacity: Math.round((battery?.percentage ?? 0) * 100)
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging
    readonly property bool plugged: battery?.state === UPowerDeviceState.PendingCharge
    readonly property bool powered: charging || plugged
    readonly property bool critical: !powered && capacity <= 15

    // blinks when the battery is critical (12 steps a second, back and forth)
    property int step: 0
    property int direction: 1
    readonly property real blink: critical ? step / 12 : 0

    Timer {
        interval: 1000 / 12
        running: root.critical && root.visible
        repeat: true
        onTriggered: {
            root.step += root.direction;
            if (root.step === 0 || root.step === 12)
                root.direction = -root.direction;
        }
    }

    visible: battery !== null
    popout: "battery"
    accent: critical ? Theme.red : !charging && capacity <= 30 ? Theme.yellow : Theme.green
    // charging: filled chip; critical: blinks until filled with red
    fill: powered ? Theme.green : Qt.tint(Theme.surface, Qt.alpha(Theme.red, blink))
    iconColor: powered ? Theme.bg : Qt.tint(accent, Qt.alpha(Theme.bg, blink))
    textColor: powered ? Theme.bg : Qt.tint(accent, Qt.alpha(Theme.bg, blink))
    icon: {
        // nf-md-battery_10 .. battery_90 are contiguous; 100 is plain battery
        const level = Math.max(1, Math.floor(capacity / 10));
        return charging ? "\u{f0084}" : plugged ? "\u{f06a5}"
            : level >= 10 ? "\u{f0079}" : String.fromCodePoint(0xf0079 + level);
    }
    text: `${capacity}%`
}
