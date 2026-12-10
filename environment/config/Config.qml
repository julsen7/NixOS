pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    readonly property alias bar: adapter.bar
    readonly property alias notifications: adapter.notifications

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
            property JsonObject notifications: JsonObject {
                property int timeoutMs: 5000
            }
        }
    }
}
