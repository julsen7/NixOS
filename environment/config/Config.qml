pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    readonly property alias bar: adapter.bar
    readonly property alias notifications: adapter.notifications
    readonly property alias weather: adapter.weather
    readonly property alias lock: adapter.lock

    FileView {
        path: Quickshell.env("HOME") + "/.config/myshell/config.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()

        JsonAdapter {
            id: adapter

            property JsonObject bar: JsonObject {
                property int height: 40
                property int workspaces: 6
            }
            property JsonObject lock: JsonObject {
                // false: the lock screen shows only which app notified you
                property bool showNotificationText: false
            }
            property JsonObject weather: JsonObject {
                property real latitude: 50.7753     // Aachen
                property real longitude: 6.0839
            }
            property JsonObject notifications: JsonObject {
                property int timeoutMs: 5000
            }
        }
    }
}
