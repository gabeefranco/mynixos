// Which bar menu is open, on which screen and under which chip.
// Can also be opened from a keybind: qs ipc call popout toggle volume
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property string name: ""
    property var screen: null
    property real center: 0

    // request from IPC, answered by the matching chip
    signal requested(string name)

    function toggle(popout, item) {
        const target = item.QsWindow.window.screen;
        if (name === popout && screen === target) {
            close();
            return;
        }
        center = item.mapToItem(null, item.width / 2, 0).x;
        screen = target;
        name = popout;
    }

    function close() {
        name = "";
    }

    IpcHandler {
        target: "popout"

        function toggle(name: string): void { root.requested(name); }
        function close(): void { root.close(); }
    }
}
