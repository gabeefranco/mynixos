import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs
import qs.modules

// App launcher on the focused screen. A leading "$" turns the prompt into a
// command line with zsh's Tab completion, run in a terminal (Enter) or as a
// background job (Ctrl+Enter); a leading
// "~" searches the folders in home, opened in a terminal (Enter) or in pcmanfm
// (Ctrl+Enter). Up/Down or Tab move, Esc or clicking outside closes.
PanelWindow {
    id: window

    required property var modelData
    screen: modelData

    readonly property bool focused: {
        const output = Niri.workspaces.find(ws => ws.is_focused)?.output;
        return output ? output === modelData.name : modelData === Quickshell.screens[0];
    }

    visible: Launcher.opened && focused
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-launcher"

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: Launcher.close()
    }

    Rectangle {
        // a fixed height, the one of a full app list, so that it stays centered
        // and the prompt doesn't move as the results change
        x: Math.round((window.width - width) / 2)
        y: Math.round((window.height - height) / 2)
        width: Math.round(Math.max(560, window.width * 0.6))
        height: 420
        radius: Theme.radius
        color: Theme.bg
        border.width: 1
        border.color: loader.item?.accent ?? Theme.blue

        // clicks inside don't close it
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // created on each opening, so it starts afresh
        Loader {
            id: loader

            x: 14
            y: 14
            width: parent.width - 28
            active: window.visible
            focus: true
            sourceComponent: content
        }
    }

    Component {
        id: content

        Column {
            id: root

            readonly property bool commandMode: input.text.startsWith("$")
            readonly property bool folderMode: input.text.startsWith("~")
            readonly property color accent: commandMode ? Theme.cyan : folderMode ? Theme.yellow : Theme.blue
            readonly property var apps: commandMode || folderMode ? [] : Launcher.search(input.text)
            readonly property var folders: folderMode ? Launcher.searchFolders(input.text.slice(1).trim()) : []

            // listed afresh each time the mode is entered
            onFolderModeChanged: {
                if (folderMode)
                    Launcher.scanFolders();
            }

            // completion menu, open while candidates is not empty
            property var candidates: []  // {word, tail}
            property int choice: 0
            property string before: ""  // the line around the completed word
            property string after: ""
            property string typed: ""  // the word as it was, for Esc

            spacing: 8
            focus: true

            function start(text) {
                input.text = text;
                input.cursorPosition = text.length;
                input.forceActiveFocus();
                closeMenu();
                list.currentIndex = 0;
            }

            function closeMenu() {
                candidates = [];
                completion.line = "";
            }

            function move(step) {
                const count = list.count;
                if (count === 0)
                    return;
                if (candidates.length > 0)
                    choose((choice + step + count) % count);
                else
                    list.currentIndex = (list.currentIndex + step + count) % count;
            }

            // puts a candidate on the line; a directory keeps its slash
            function choose(index) {
                choice = index;
                list.currentIndex = index;
                const candidate = candidates[index];
                const word = candidate.word + (candidate.tail === "/" ? "/" : "");
                input.text = before + word + after;
                input.cursorPosition = before.length + word.length;
            }

            function accept() {
                const candidate = candidates[choice];
                const at = input.cursorPosition;
                if (candidate.tail === " " && input.text[at] !== " ") {
                    input.insert(at, " ");
                    input.cursorPosition = at + 1;
                }
                closeMenu();
            }

            function complete() {
                const head = input.text.slice(0, input.cursorPosition);
                const line = head.replace(/^\$\s*/, "");
                if (line === "" || completion.running)
                    return;
                completion.head = head;
                completion.tail = input.text.slice(input.cursorPosition);
                completion.line = line;
                completion.running = true;
            }

            // zsh's answer to the Tab, as "word typed \t replacement \t tail"
            function completed(output) {
                // the line changed while zsh was thinking
                if (completion.line === "" || input.text !== completion.head + completion.tail)
                    return;
                const found = [];
                for (const row of output.split("\n")) {
                    // not destructured: QML keeps the previous row's values
                    const fields = row.split("\t");
                    if (fields.length !== 3 || !completion.head.endsWith(fields[0])
                            || /(^|\/)\.\.?$/.test(fields[1]))
                        continue;
                    typed = fields[0];
                    found.push({word: fields[1], tail: fields[2]});
                }
                if (found.length === 0)
                    return;
                before = completion.head.slice(0, completion.head.length - typed.length);
                after = completion.tail;
                candidates = found;
                choose(0);
                // the only one: nothing to choose
                if (found.length === 1)
                    accept();
            }

            function openFolder(index, files) {
                if (folders[index]) {
                    Launcher.openFolder(folders[index].dir, files);
                    Launcher.close();
                }
            }

            function runCommand(background) {
                const command = input.text.slice(1).trim();
                if (command === "")
                    return;
                if (background)
                    Jobs.run(command);
                else
                    Launcher.runInTerminal(command);
                Launcher.close();
            }

            function activate() {
                if (folderMode) {
                    openFolder(list.currentIndex, false);
                } else if (candidates.length > 0) {
                    accept();
                } else if (commandMode) {
                    runCommand(false);
                } else if (apps[list.currentIndex]) {
                    Launcher.launch(apps[list.currentIndex]);
                    Launcher.close();
                }
            }

            function cancel() {
                if (candidates.length === 0) {
                    Launcher.close();
                    return;
                }
                input.text = before + typed + after;
                input.cursorPosition = before.length + typed.length;
                closeMenu();
            }

            Component.onCompleted: start(Launcher.initial)

            Connections {
                target: Launcher

                function onReset(text) {
                    root.start(text);
                }
            }

            Process {
                id: completion

                property string head: ""
                property string tail: ""
                property string line: ""

                workingDirectory: Quickshell.env("HOME")
                command: ["timeout", "8", "zsh", "-f", Quickshell.shellPath("complete.zsh"), line]
                stdout: StdioCollector {
                    onStreamFinished: root.completed(text)
                }
            }

            Rectangle {
                width: parent.width
                height: 32
                radius: Theme.radius
                color: "transparent"
                border.width: 1
                border.color: root.accent

                Icon {
                    id: symbol

                    x: 9
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.commandMode ? "\u{f018d}" : root.folderMode ? "\u{f024b}" : "\u{f0349}"
                    color: root.accent
                }

                Label {
                    x: input.x
                    anchors.verticalCenter: parent.verticalCenter
                    visible: input.text === ""
                    text: "Search apps · $ command · ~ folder"
                    color: Qt.alpha(root.accent, 0.6)
                }

                TextInput {
                    id: input

                    anchors.fill: parent
                    anchors.leftMargin: symbol.x + symbol.width + 8
                    anchors.rightMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    focus: true
                    color: Theme.shade(root.accent)
                    selectionColor: root.accent
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize

                    // only typing, not what completion writes
                    onTextEdited: {
                        root.closeMenu();
                        list.currentIndex = 0;
                    }
                    onAccepted: root.activate()

                    Keys.onPressed: event => {
                        const ctrl = event.modifiers & Qt.ControlModifier;
                        if (event.key === Qt.Key_Escape)
                            root.cancel();
                        else if (root.folderMode && ctrl
                                && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter))
                            root.openFolder(list.currentIndex, true);
                        else if (root.commandMode && ctrl
                                && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter))
                            root.runCommand(true);
                        else if (event.key === Qt.Key_Backtab)
                            root.move(-1);
                        else if (event.key === Qt.Key_Tab && root.commandMode && root.candidates.length === 0)
                            root.complete();
                        else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Down
                                || (ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N)))
                            root.move(1);
                        else if (event.key === Qt.Key_Up
                                || (ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P)))
                            root.move(-1);
                        else
                            return;
                        event.accepted = true;
                    }
                }
            }

            Label {
                visible: !root.commandMode && !root.folderMode && root.apps.length === 0
                text: "No apps found"
                color: Theme.shade(root.accent)
            }

            Label {
                visible: root.commandMode
                width: parent.width
                // with the completion menu open, Enter only takes the candidate
                text: (root.candidates.length > 0 ? "Enter: accept" : "Enter: run in terminal")
                    + " · Ctrl+Enter: run in background · Tab: complete"
                elide: Text.ElideRight
                color: Theme.shade(root.accent)
            }

            Label {
                visible: root.folderMode
                width: parent.width
                text: (root.folders.length === 0 ? "No folders found · " : "")
                    + "Enter: open in terminal · Ctrl+Enter: open in pcmanfm"
                elide: Text.ElideRight
                color: Theme.shade(root.accent)
            }

            ListView {
                id: list

                readonly property int rowHeight: root.commandMode || root.folderMode ? 22 : 44

                width: parent.width
                height: Math.min(count, rowHeight === 22 ? 16 : 8) * rowHeight
                visible: count > 0
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 0
                model: root.commandMode ? root.candidates : root.folderMode ? root.folders : root.apps

                delegate: MouseArea {
                    id: row

                    required property var modelData
                    required property int index
                    // a candidate has a word, a folder a dir; the rest are apps
                    readonly property bool candidate: modelData.word !== undefined
                    readonly property bool folder: modelData.dir !== undefined
                    readonly property bool app: !candidate && !folder

                    width: ListView.view.width
                    height: ListView.view.rowHeight
                    hoverEnabled: true
                    onClicked: mouse => {
                        if (folder) {
                            root.openFolder(index, mouse.modifiers & Qt.ControlModifier);
                        } else if (candidate) {
                            root.choose(index);
                            root.accept();
                        } else {
                            Launcher.launch(modelData);
                            Launcher.close();
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radius
                        color: Qt.alpha(root.accent, row.ListView.isCurrentItem ? 0.2
                            : row.containsMouse ? 0.1 : 0)
                    }

                    Label {
                        visible: row.candidate
                        x: 8
                        width: parent.width - 16
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideMiddle
                        // the last part of a path is what tells them apart
                        text: row.candidate
                            ? row.modelData.word.replace(/^.*\/(?=.)/, "") + (row.modelData.tail === "/" ? "/" : "")
                            : ""
                        color: row.ListView.isCurrentItem ? root.accent : Theme.shade(root.accent)
                    }

                    Label {
                        visible: row.folder
                        x: 8
                        width: parent.width - 16
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideMiddle
                        text: !row.folder ? "" : row.modelData.dir === "" ? "~" : "~/" + row.modelData.dir
                        color: row.ListView.isCurrentItem ? root.accent : Theme.shade(root.accent)
                    }

                    Image {
                        id: logo

                        visible: row.app
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 30
                        height: 30
                        sourceSize: Qt.size(60, 60)
                        asynchronous: true
                        fillMode: Image.PreserveAspectFit
                        source: {
                            if (!row.app)
                                return "";
                            const icon = row.modelData.icon;
                            if (icon.startsWith("/"))
                                return "file://" + icon;
                            return Quickshell.iconPath(icon || "application-x-executable",
                                "application-x-executable");
                        }
                    }

                    Column {
                        visible: row.app
                        anchors.left: logo.right
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter

                        Label {
                            width: parent.width
                            elide: Text.ElideRight
                            text: row.app ? row.modelData.name : ""
                            color: root.accent
                            font.bold: true
                        }

                        Label {
                            width: parent.width
                            visible: text !== ""
                            elide: Text.ElideRight
                            maximumLineCount: 1
                            text: !row.app ? ""
                                : (row.modelData.comment || row.modelData.genericName).replace(/\s+/g, " ")
                            color: Theme.inkColor
                        }
                    }
                }
            }
        }
    }
}
