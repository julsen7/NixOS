pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool doNotDisturb: false
    // Collected while the screen is locked, cleared on unlock.
    property var missed: []
    readonly property var list: server.trackedNotifications

    Connections {
        target: Visibility
        function onLockedChanged(): void {
            if (!Visibility.locked)
                root.missed = [];
        }
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        actionsSupported: true

        onNotification: n => {
            if (Visibility.locked)
                root.missed = [{ app: n.appName, summary: n.summary }, ...root.missed].slice(0, 20);
            n.tracked = !root.doNotDisturb || n.urgency === NotificationUrgency.Critical;
        }
    }
}
