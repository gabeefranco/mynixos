import QtQuick
import qs

Module {
    popout: "network"
    maxTextWidth: 120
    tooltip: text
    accent: Net.online ? Theme.cyan : Theme.red
    icon: !Net.online ? "\u{f05aa}" : Net.onWifi ? "\u{f05a9}" : "\u{f0200}"
    text: !Net.online ? "" : Net.onWifi ? Net.wifiNetwork?.name ?? "" : Net.address
}
