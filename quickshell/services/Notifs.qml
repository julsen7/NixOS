pragma Singleton

import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool doNotDisturb: false
    readonly property var list: server.trackedNotifications

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        actionsSupported: true

        onNotification: n => {
            n.tracked = !root.doNotDisturb || n.urgency === NotificationUrgency.Critical;
        }
    }
}
