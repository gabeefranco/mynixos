// Solarized light/dark — https://ethanschoonover.com/solarized/
// themeset switches the theme live with: qs ipc call theme set dark|light
// At startup the theme comes from the same state file themeset writes.
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property string name: stateFile.text().trim() === "light" ? "light" : "dark"
    readonly property bool light: name === "light"

    // Solarized base tones. In light mode neutral text uses base02, much
    // darker than waybar's, for contrast
    readonly property color bg: light ? "#fdf6e3" : "#002b36"
    readonly property color surface: light ? "#eee8d5" : "#073642"
    readonly property color comment: light ? "#93a1a1" : "#586e75"
    readonly property color inkColor: light ? "#073642" : "#93a1a1"

    // accent colors (same in both variants)
    readonly property color yellow: "#b58900"
    readonly property color orange: "#cb4b16"
    readonly property color red: "#dc322f"
    readonly property color magenta: "#d33682"
    readonly property color violet: "#6c71c4"
    readonly property color blue: "#268bd2"
    readonly property color cyan: "#2aa198"
    readonly property color green: "#859900"

    // accent shade for secondary text in the menus
    function shade(accent) {
        return light ? Qt.darker(accent, 1.35) : Qt.lighter(accent, 1.25);
    }

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 13
    readonly property int iconSize: 15

    readonly property int barHeight: 30
    readonly property int chipHeight: 22
    readonly property int radius: 4
    readonly property int spacing: 6
    readonly property int animation: 150

    FileView {
        id: stateFile
        path: Quickshell.env("HOME") + "/.config/nvim/theme"
        blockLoading: true
        printErrors: false
    }

    IpcHandler {
        target: "theme"

        function set(name: string): void {
            if (name === "dark" || name === "light")
                root.name = name;
        }
        function get(): string { return root.name; }
    }
}
