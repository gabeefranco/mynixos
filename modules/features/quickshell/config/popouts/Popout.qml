import Quickshell
import Quickshell.Wayland
import QtQuick
import qs

// Layer over the screen (below the bar) holding the open menu. Clicking outside
// or pressing Esc closes it.
PanelWindow {
    id: window

    required property var modelData
    screen: modelData

    visible: Popouts.name !== "" && Popouts.screen === modelData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    margins.top: Theme.barHeight
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-popout"

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: Popouts.close()
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Popouts.close()

        Rectangle {
            x: Math.round(Math.max(8, Math.min(window.width - width - 8, Popouts.center - width / 2)))
            y: 6
            width: loader.width + 28
            height: loader.height + 28
            radius: Theme.radius
            color: Theme.bg
            border.width: 1
            border.color: loader.item?.accent ?? Theme.comment

            // clicks inside the menu don't close it
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
            }

            Loader {
                id: loader

                x: 14
                y: 14
                active: window.visible
                sourceComponent: ({
                    volume: volume,
                    brightness: brightness,
                    power: power,
                    clock: clock,
                    network: network,
                    bluetooth: bluetooth,
                    battery: battery,
                    performance: performance,
                    media: media,
                    notifications: notifications,
                    kdeconnect: kdeconnect,
                    jobs: jobs
                })[Popouts.name] ?? null
            }
        }
    }

    Component { id: volume; VolumePopout {} }
    Component { id: brightness; BrightnessPopout {} }
    Component { id: power; PowerPopout {} }
    Component { id: clock; ClockPopout {} }
    Component { id: network; NetworkPopout {} }
    Component { id: bluetooth; BluetoothPopout {} }
    Component { id: battery; BatteryPopout {} }
    Component { id: performance; PerformancePopout {} }
    Component { id: media; MediaPopout {} }
    Component { id: notifications; NotificationsPopout {} }
    Component { id: kdeconnect; KdeConnectPopout {} }
    Component { id: jobs; JobsPopout {} }
}
