// Material-style bar for niri, with Solarized colors (Theme.qml).
// Docs: https://quickshell.org/docs/v0.3.2/
// Requires JetBrainsMono Nerd Font.

//@ pragma UseQApplication
// ^ needed for the tray context menus

import Quickshell
import Quickshell.Io
import QtQuick
import qs.popouts

ShellRoot {
    id: root

    // niri-fullscreen-mode hides the bar over IPC; the link is only read here
    // so that a restart during fullscreen mode doesn't show the bar
    property bool shown: fullscreenLink.text() === ""

    onShownChanged: Popouts.close()

    FileView {
        id: fullscreenLink
        path: Quickshell.env("HOME") + "/.config/niri/fullscreen.kdl"
        blockLoading: true
        printErrors: false
    }

    // qs ipc call bar setVisible true|false, or toggle
    // (a function named "show" would clash with the "qs ipc show" subcommand)
    IpcHandler {
        target: "bar"

        function setVisible(visible: bool): void { root.shown = visible; }
        function toggle(): void { root.shown = !root.shown; }
    }

    Variants {
        model: Quickshell.screens

        Popout {}
    }

    Variants {
        model: Quickshell.screens

        LauncherWindow {}
    }

    Variants {
        model: Quickshell.screens

        Toasts {
            barShown: root.shown
        }
    }

    Variants {
        model: Quickshell.screens

        Bar {
            visible: root.shown
        }
    }
}
