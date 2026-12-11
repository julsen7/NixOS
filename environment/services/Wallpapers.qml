pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root
    
    readonly property string defaultPath: Quickshell.shellPath("assets/default_wallpaper.jpg")
    readonly property string path: adapter.path || defaultPath

    function select(file: string): void {
        adapter.path = file;
    }

    FileView {
        path: Quickshell.statePath("wallpaper.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter
            property string path: ""
        }
    }

    IpcHandler {
        target: "wallpaper"
        function set(file: string): void { adapter.path = file; }
        function reset(): void { adapter.path = ""; }
    }
}
