// Background commands, each one a transient systemd user unit (qs-job-*), so
// they survive a bar restart and their output goes to the journal. Finished
// ones stay listed until dismissed.
// qs ipc call jobs run "<command>"
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property var jobs: []  // {unit, command, state, code, start, end}, oldest first
    readonly property var running: jobs.filter(j => j.state === "running")
    readonly property var finished: jobs.filter(j => j.state !== "running")
    readonly property var failed: jobs.filter(j => j.state === "failed")
    property real now: Date.now() / 1000
    property var ports: ({})  // listening ports by unit, see scanPorts

    function run(command) {
        const unit = `qs-job-${Date.now()}`;
        started = [...started, unit + ".service"];
        launcher.createObject(root, {
            command: ["systemd-run", "--user", "--quiet", `--unit=${unit}`, `--description=${command}`,
                "--expand-environment=no", "--remain-after-exit", "--property=TimeoutStopSec=10",
                `--working-directory=${Quickshell.env("HOME")}`, "--", "zsh", "-lc", command]
        });
    }

    // stops a running job, or forgets a finished one
    function remove(units) {
        if (units.length === 0)
            return;
        Quickshell.execDetached(["sh", "-c",
            'systemctl --user stop "$@"; systemctl --user reset-failed "$@" 2>/dev/null', "sh", ...units]);
        debounce.restart();
    }

    function showOutput(unit) {
        Quickshell.execDetached(["alacritty", "--title", "Job output", "-e",
            "journalctl", "--user", "-u", unit, "-o", "cat", "-n", "1000", "-f"]);
    }

    function elapsed(job) {
        const seconds = Math.max(0, Math.round((job.end || now) - job.start));
        if (seconds < 60)
            return `${seconds}s`;
        if (seconds < 3600)
            return `${Math.floor(seconds / 60)}m ${seconds % 60}s`;
        return `${Math.floor(seconds / 3600)}h ${Math.floor(seconds % 3600 / 60)}m`;
    }

    function refresh() {
        query.running = true;
    }

    // TCP ports listened on, and UDP ports below the ephemeral range, by
    // any process of a job
    function scanPorts() {
        scan.running = true;
    }

    Process {
        id: scan

        command: ["sh", "-c", "ss -Hlntup | while read -r proto _ _ _ address _ users; do "
            + "for pid in $(echo \"$users\" | grep -o 'pid=[0-9]*' | cut -d= -f2); do "
            + "unit=$(grep -o 'qs-job-[0-9]*\\.service' /proc/$pid/cgroup 2>/dev/null | head -n1); "
            + "[ -n \"$unit\" ] && echo \"$unit $proto ${address##*:}\"; done; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                for (const row of text.split("\n")) {
                    const fields = row.split(" ");
                    if (fields.length !== 3)
                        continue;
                    const unit = fields[0], proto = fields[1], port = fields[2];
                    if (proto === "udp" && Number(port) >= 32768)
                        continue;
                    const label = proto === "udp" ? `${port}/udp` : port;
                    found[unit] = found[unit] ?? [];
                    if (!found[unit].includes(label))
                        found[unit].push(label);
                }
                root.ports = found;
            }
        }
    }

    // parses the blocks of "systemctl show"
    function update(output) {
        const list = [];
        for (const block of output.split("\n\n")) {
            const unit = {};
            for (const line of block.split("\n")) {
                const at = line.indexOf("=");
                if (at > 0)
                    unit[line.slice(0, at)] = line.slice(at + 1);
            }
            // stopped units linger as inactive for a moment
            if (!unit.Id || unit.ActiveState === "inactive" || unit.ActiveState === "deactivating")
                continue;
            const state = unit.ActiveState === "failed" ? "failed"
                : unit.SubState === "exited" ? "done" : "running";
            const time = value => Number((value ?? "").slice(1)) || 0;
            list.push({
                unit: unit.Id,
                command: unit.Description,
                state: state,
                code: Number(unit.ExecMainStatus),
                start: time(unit.ExecMainStartTimestamp),
                end: state === "running" ? 0 : time(unit.ExecMainExitTimestamp)
            });
        }
        list.sort((a, b) => a.unit.localeCompare(b.unit));

        // tell about the ones that finished since the last look
        for (const job of list) {
            const before = jobs.find(j => j.unit === job.unit);
            if (job.state !== "running" && (before ? before.state === "running" : started.includes(job.unit)))
                Quickshell.execDetached(["notify-send", "--app-name=Jobs",
                    ...(job.state === "failed" ? ["--urgency=critical"] : []),
                    job.state === "failed" ? `Job failed (exit ${job.code})` : "Job finished", job.command]);
        }
        started = started.filter(unit => !list.some(j => j.unit === unit));
        now = Date.now() / 1000;
        jobs = list;
    }

    // launched but not seen yet: they may finish before the first look
    property var started: []

    Component {
        id: launcher

        Process {
            id: process

            running: true
            stderr: StdioCollector { id: errors }
            onExited: code => {
                if (code === 0) {
                    root.refresh();
                    debounce.restart();  // in case a query was already under way
                } else {
                    Quickshell.execDetached(["notify-send", "--app-name=Jobs", "--urgency=critical",
                        "Job did not start", errors.text.trim()]);
                }
                process.destroy();
            }
        }
    }

    Process {
        id: query
        running: true
        command: ["systemctl", "--user", "show", "qs-job-*", "--timestamp=unix",
            "--property=Id,Description,ActiveState,SubState,ExecMainStatus,ExecMainStartTimestamp,ExecMainExitTimestamp"]
        stdout: StdioCollector {
            onStreamFinished: root.update(text)
        }
    }

    Timer {
        id: debounce
        interval: 500
        onTriggered: root.refresh()
    }

    // fast while something runs; slow otherwise, for jobs changed from outside
    Timer {
        interval: root.running.length > 0 ? 1000 : 10000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    IpcHandler {
        target: "jobs"

        function run(command: string): void { root.run(command); }
    }
}
