import QtQuick
import qs

// Memory on the chip; the menu shows CPU, memory, disk, GPU and temperatures.
Module {
    popout: "performance"
    accent: SysStats.percentage >= 90 ? Theme.red : SysStats.percentage >= 70 ? Theme.yellow : Theme.violet
    icon: "\u{f035b}"
    text: `${SysStats.used.toFixed(1)}G/${SysStats.total.toFixed(1)}G`
}
