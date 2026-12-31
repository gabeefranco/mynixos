// Workspace state from the niri IPC event stream ($NIRI_SOCKET).
// https://niri-wm.github.io/niri/IPC.html
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property var workspaces: []

    function focus(workspace) {
        Quickshell.execDetached(["niri", "msg", "action", "focus-workspace",
            workspace.name ?? String(workspace.idx)]);
    }

    function update(change) {
        workspaces = workspaces.map(ws => Object.assign({}, ws, change(ws)));
    }

    function handle(event) {
        if (event.WorkspacesChanged) {
            workspaces = event.WorkspacesChanged.workspaces;
        } else if (event.WorkspaceActivated) {
            const { id, focused } = event.WorkspaceActivated;
            const output = workspaces.find(ws => ws.id === id)?.output;
            update(ws => ({
                is_active: ws.output === output ? ws.id === id : ws.is_active,
                is_focused: focused ? ws.id === id : ws.is_focused
            }));
        } else if (event.WorkspaceActiveWindowChanged) {
            const { workspace_id, active_window_id } = event.WorkspaceActiveWindowChanged;
            update(ws => ws.id === workspace_id ? { active_window_id } : {});
        } else if (event.WorkspaceUrgencyChanged) {
            const { id, urgent } = event.WorkspaceUrgencyChanged;
            update(ws => ws.id === id ? { is_urgent: urgent } : {});
        }
    }

    Socket {
        path: Quickshell.env("NIRI_SOCKET") ?? ""
        connected: path !== ""

        onConnectedChanged: {
            if (connected) {
                write('"EventStream"\n');
                flush();
            }
        }

        parser: SplitParser {
            onRead: line => root.handle(JSON.parse(line))
        }
    }
}
