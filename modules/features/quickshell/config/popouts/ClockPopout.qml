import Quickshell
import QtQuick
import qs
import qs.modules

// Month calendar; arrows or scrolling change the month.
Column {
    id: root

    readonly property color accent: Theme.yellow
    property int offset: 0

    readonly property var locale: Qt.locale()
    readonly property int start: locale.firstDayOfWeek % 7
    readonly property date today: clock.date
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property string todayKey: today.toDateString()
    // 6 weeks, including the end of the previous month and the start of the next
    readonly property var days: {
        const lead = (month.getDay() - start + 7) % 7;
        return Array.from({ length: 42 }, (_, i) =>
            new Date(month.getFullYear(), month.getMonth(), 1 - lead + i));
    }

    width: 7 * 34
    spacing: 8

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    PanelHeader {
        accent: root.accent
        icon: "\u{f00ed}"
        title: root.locale.standaloneMonthName(root.month.getMonth()) + " " + root.month.getFullYear()

        PanelButton {
            accent: root.accent
            icon: "\u{f0141}"
            onClicked: root.offset--
        }

        PanelButton {
            accent: root.accent
            icon: "\u{f00f6}"
            enabled: root.offset !== 0
            onClicked: root.offset = 0
        }

        PanelButton {
            accent: root.accent
            icon: "\u{f0142}"
            onClicked: root.offset++
        }
    }

    MouseArea {
        width: parent.width
        height: grid.height
        onWheel: wheel => root.offset += wheel.angleDelta.y > 0 ? -1 : 1

        Grid {
            id: grid
            columns: 7

            Repeater {
                model: 7

                Label {
                    required property int index

                    width: 34
                    height: 24
                    horizontalAlignment: Text.AlignHCenter
                    text: root.locale.standaloneDayName((root.start + index) % 7, Locale.ShortFormat).slice(0, 2)
                    color: Theme.shade(root.accent)
                    font.bold: true
                }
            }

            Repeater {
                model: root.days

                Rectangle {
                    id: cell

                    required property var modelData
                    readonly property bool isToday: modelData.toDateString() === root.todayKey
                    readonly property bool inMonth: modelData.getMonth() === root.month.getMonth()

                    width: 34
                    height: 26
                    radius: Theme.radius
                    color: isToday ? root.accent : "transparent"

                    Label {
                        anchors.centerIn: parent
                        text: cell.modelData.getDate()
                        color: cell.isToday ? Theme.bg
                            : cell.inMonth ? Theme.shade(root.accent)
                            : Theme.comment
                    }
                }
            }
        }
    }
}
