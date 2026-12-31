import Quickshell
import qs

Module {
    accent: Theme.yellow
    icon: Theme.light ? "\u{f0599}" : "\u{f0594}"
    tooltip: `${Theme.name} theme — click to toggle`
    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/scripts/themeset", "toggle"])
}
