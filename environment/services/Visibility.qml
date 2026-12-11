pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool launcher: false
    property bool controlCenter: false
    property bool session: false
    property bool locked: false
    property bool settings: false       // normal window, not closed by closeAll()
    property int settingsTab: 0

    function openSettings(tab: int): void {
        closeAll();
        settingsTab = tab;
        settings = true;
    }

    function toggle(name: string): void {
        if (name === "settings") {
            settings = !settings;
            return;
        }
        if (!["launcher", "controlCenter", "session"].includes(name))
            return;
        const open = !root[name];
        closeAll();
        root[name] = open;
    }

    function closeAll(): void {
        launcher = false;
        controlCenter = false;
        session = false;
    }

    function lock(): void {
        closeAll();
        locked = true;
    }

    IpcHandler {
        target: "panels"
        function toggle(name: string): void { root.toggle(name); }
        function lock(): void { root.lock(); }
    }
}
