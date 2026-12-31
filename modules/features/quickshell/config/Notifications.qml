// Notification server: the bar is the desktop's notification daemon.
pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    property bool dnd: false  // do not disturb: no popups, except critical ones
    property var popups: []  // on screen right now, newest first
    property var times: ({})  // arrival time by notification id
    readonly property var history: server.trackedNotifications.values.slice().reverse()
    readonly property int count: history.length
    readonly property int limit: 50

    function hidePopup(notification) {
        popups = popups.filter(n => n !== notification);
        // transient notifications don't belong in the history
        if (notification?.transient)
            notification.expire();
    }

    function hideAllPopups() {
        for (const notification of popups.slice())
            hidePopup(notification);
    }

    function clear() {
        for (const notification of history)
            notification.dismiss();
    }

    NotificationServer {
        id: server

        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true
        keepOnReload: true

        onNotification: notification => {
            notification.tracked = true;
            root.times[notification.id] = new Date();
            notification.closed.connect(() => root.popups = root.popups.filter(n => n !== notification));

            // carried over from before a config reload: history only
            if (notification.lastGeneration)
                return;
            if (!root.dnd || notification.urgency === NotificationUrgency.Critical)
                root.popups = [notification, ...root.popups.filter(n => n !== notification)];
            else if (notification.transient)
                notification.expire();

            const tracked = server.trackedNotifications.values;
            if (tracked.length > root.limit)
                tracked[0].dismiss();
        }
    }

    IpcHandler {
        target: "notifications"

        function toggleDnd(): void { root.dnd = !root.dnd; }
        function clear(): void { root.clear(); }
    }
}
