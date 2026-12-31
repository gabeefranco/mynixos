import Quickshell
import QtQuick
import qs
import qs.modules

// Running and finished background jobs, newest first.
Column {
    id: root

    readonly property color accent: Theme.cyan

    width: 380
    spacing: 8

    Component.onCompleted: Jobs.refresh()

    // only while the menu is open
    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: Jobs.scanPorts()
    }

    PanelHeader {
        accent: root.accent
        icon: "\u{f018d}"
        title: "Jobs"

        PanelButton {
            accent: root.accent
            icon: "\u{f0415}"
            text: "New"
            onClicked: {
                Launcher.open("$ ");
            }
        }

        PanelButton {
            accent: root.accent
            enabled: Jobs.finished.length > 0
            icon: "\u{f01b4}"
            onClicked: Jobs.remove(Jobs.finished.map(j => j.unit))
        }
    }

    Label {
        visible: Jobs.jobs.length === 0
        text: "No jobs"
        color: Theme.shade(root.accent)
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 420)
        visible: count > 0
        clip: true
        spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        // by unit name, so a refresh updates the rows instead of rebuilding them
        model: ScriptModel { values: Jobs.jobs.map(j => j.unit).reverse() }

        delegate: Rectangle {
            id: item

            required property var modelData
            readonly property var job: Jobs.jobs.find(j => j.unit === modelData)
            readonly property color tone: job?.state === "failed" ? Theme.red
                : job?.state === "done" ? Theme.green : root.accent

            width: ListView.view.width
            height: body.height + 12
            radius: Theme.radius
            color: Qt.alpha(tone, 0.11)

            Column {
                id: body

                x: 8
                y: 6
                width: parent.width - 16
                spacing: 4

                Label {
                    width: parent.width
                    wrapMode: Text.WrapAnywhere
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    text: item.job?.command ?? ""
                    color: item.tone
                    font.bold: true
                }

                Label {
                    text: !item.job ? ""
                        : (item.job.state === "running" ? "Running"
                            : item.job.state === "done" ? "Done" : `Failed (exit ${item.job.code})`)
                        + " · " + Jobs.elapsed(item.job)
                    color: Theme.shade(item.tone)
                }

                Label {
                    readonly property var ports: Jobs.ports[item.modelData] ?? []

                    visible: item.job?.state === "running" && ports.length > 0
                    width: parent.width
                    wrapMode: Text.Wrap
                    text: (ports.length > 1 ? "Ports " : "Port ") + ports.join(" · ")
                    color: item.tone
                }

                Row {
                    spacing: 6

                    PanelButton {
                        accent: item.tone
                        icon: "\u{f0219}"
                        text: "Output"
                        onClicked: {
                            Jobs.showOutput(item.modelData);
                            Popouts.close();
                        }
                    }
                    PanelButton {
                        accent: item.tone
                        icon: item.job?.state === "running" ? "\u{f04db}" : "\u{f0156}"
                        text: item.job?.state === "running" ? "Stop" : "Dismiss"
                        onClicked: Jobs.remove([item.modelData])
                    }
                }
            }
        }
    }
}
