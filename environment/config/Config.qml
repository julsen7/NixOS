pragma Singleton
import Quickshell
import Quickshell.Io

// User settings. Every option has a default, so the JSON file is optional.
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
                property int height: 34
                property int workspaces: 5
            }
            property JsonObject notifications: JsonObject {
                property int timeoutMs: 5000
            }
        }
    }
}
