// State of the launcher (popouts/LauncherWindow.qml): whether it is open, app
// launching and how often each app was used, and the folders in home.
// qs ipc call launcher toggle | commandMode | close
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool opened: false
    property string initial: ""  // text to start with; "$ " is command mode
    property var uses: ({})  // launches by desktop entry id
    property var folders: []  // every folder in home, relative to it

    signal reset(string text)  // asked to open while already open

    function open(text) {
        Popouts.close();
        initial = text;
        if (opened)
            reset(text);
        opened = true;
    }

    function close() {
        opened = false;
    }

    function launch(entry) {
        let command = [...entry.command];
        if (entry.runInTerminal)
            command = ["alacritty", "-e", ...command];
        if (entry.workingDirectory)
            command = ["sh", "-c", 'cd "$0" && exec "$@"', entry.workingDirectory, ...command];
        // through niri, so apps get the session's environment, not the bar's
        Quickshell.execDetached(["niri", "msg", "action", "spawn", "--", ...command]);

        uses = Object.assign({}, uses, {[entry.id]: (uses[entry.id] ?? 0) + 1});
        history.setText(JSON.stringify(uses));
    }

    // how well an app matches: 0 is not at all
    function score(entry, query) {
        if (query === "")
            return 1;
        const name = entry.name.toLowerCase();
        if (name.startsWith(query))
            return 5;
        if (name.split(/[\s\-_.]+/).some(word => word.startsWith(query)))
            return 4;
        if (name.includes(query))
            return 3;
        const other = [entry.genericName, entry.comment, entry.execString, entry.id, ...(entry.keywords ?? [])];
        if (other.join("\n").toLowerCase().includes(query))
            return 2;
        // the letters in order, as in "lwf" for LibreWolf
        let at = -1;
        for (const letter of query) {
            at = name.indexOf(letter, at + 1);
            if (at < 0)
                return 0;
        }
        return 1;
    }

    // best match first, then the most used
    function search(query) {
        const wanted = query.trim().toLowerCase();
        return DesktopEntries.applications.values
            .filter(entry => !entry.noDisplay)
            .map(entry => ({entry: entry, score: score(entry, wanted)}))
            .filter(match => match.score > 0)
            .sort((a, b) => b.score - a.score
                || (uses[b.entry.id] ?? 0) - (uses[a.entry.id] ?? 0)
                || a.entry.name.localeCompare(b.entry.name))
            .map(match => match.entry);
    }

    function scanFolders() {
        scan.running = true;
    }

    // Folders whose path matches, best first; {dir: ""} is home itself. Hidden
    // ones only when the query has a dot. fd doesn't follow links, so nothing
    // outside home shows up
    function searchFolders(query) {
        const wanted = query.replace(/^\//, "").toLowerCase();
        const hidden = wanted.includes(".");
        const found = [];
        for (const dir of folders) {
            if (!hidden && (dir.startsWith(".") || dir.includes("/.")))
                continue;
            const path = dir.toLowerCase();
            const name = path.slice(path.lastIndexOf("/") + 1);
            let rank = wanted === "" || name.startsWith(wanted) ? 4
                : name.includes(wanted) ? 3
                : path.includes(wanted) ? 2 : 1;
            if (rank === 1) {
                let at = -1;
                if ([...wanted].some(letter => (at = path.indexOf(letter, at + 1)) < 0))
                    continue;
            }
            found.push({dir: dir, rank: rank, depth: dir.split("/").length});
        }
        found.sort((a, b) => b.rank - a.rank || a.depth - b.depth || a.dir.localeCompare(b.dir));
        if (wanted === "")
            found.unshift({dir: ""});
        return found.slice(0, 100);
    }

    // in a new terminal that stays as a shell afterwards. Interactive, so the
    // aliases work; the trap keeps Ctrl+C from closing it with the command
    function runInTerminal(command) {
        Quickshell.execDetached(["niri", "msg", "action", "spawn", "--",
            "alacritty", "--working-directory", Quickshell.env("HOME"), "-e",
            "zsh", "-ic", 'trap : INT; eval "$1"; trap - INT; exec zsh -i', "zsh", command]);
    }

    // in a terminal, or in the file manager
    function openFolder(dir, files) {
        const path = Quickshell.env("HOME") + (dir === "" ? "" : "/" + dir);
        Quickshell.execDetached(["niri", "msg", "action", "spawn", "--",
            ...(files ? ["pcmanfm", path] : ["alacritty", "--working-directory", path])]);
    }

    Process {
        id: scan

        command: ["fd", "--type", "d", "--hidden", "--exclude", ".git", "--exclude", ".cache",
            "--base-directory", Quickshell.env("HOME")]
        stdout: StdioCollector {
            onStreamFinished: root.folders = text.split("\n").filter(line => line)
                .map(line => line.replace(/^\.\//, "").replace(/\/$/, ""))
        }
    }

    FileView {
        id: history
        path: Quickshell.env("HOME") + "/.local/state/quickshell-launcher.json"
        blockLoading: true
        printErrors: false
        onLoaded: {
            try {
                root.uses = JSON.parse(text()) ?? {};
            } catch (error) {}
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            if (root.opened)
                root.close();
            else
                root.open("");
        }
        function commandMode(): void { root.open("$ "); }
        function close(): void { root.close(); }
    }
}
