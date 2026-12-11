pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root
    
    readonly property string defaultPath: Quickshell.shellPath("assets/default_wallpaper.jpg")
    property string preview: ""         // shown but not saved
    readonly property string saved: adapter.path || defaultPath
    readonly property string path: preview || saved

    function select(file: string): void {
        adapter.path = file;
        preview = "";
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
        function set(file: string): void { root.select(file); }
        function reset(): void { root.select(""); }
    }
}
