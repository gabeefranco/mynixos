import QtQuick
import qs

// The running commands; once none runs, how the finished ones went. Hidden
// without jobs.
Module {
    // newest first
    readonly property var commands: Jobs.running.map(j => j.command).reverse()

    function clip(command) {
        return command.length > 18 ? command.slice(0, 17) + "…" : command;
    }

    visible: Jobs.jobs.length > 0
    popout: "jobs"
    accent: Jobs.failed.length > 0 ? Theme.red : commands.length > 0 ? Theme.cyan : Theme.green
    icon: Jobs.failed.length > 0 ? "\u{f0026}" : commands.length > 0 ? "\u{f018d}" : "\u{f012c}"
    text: commands.length === 0 ? `${Jobs.finished.length} ${Jobs.failed.length > 0 ? "finished" : "done"}`
        : clip(commands[0]) + (commands.length > 1 ? ` +${commands.length - 1}` : "")
    tooltip: commands.join("\n")
}
