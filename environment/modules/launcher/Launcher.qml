import Quickshell
import Quickshell.Io
import qs.services

Scope {
    IpcHandler {
        target: "launcher"
        function toggle(): void { loader.activeAsync = !loader.activeAsync; }
    }

    LazyLoader {
        id: loader
        LauncherWindow {}   // your PanelWindow, in the same folder
    }

    LazyLoader {
        active: Visibility.launcher
        LauncherWindow {}
    }
}