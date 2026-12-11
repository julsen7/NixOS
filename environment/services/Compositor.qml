pragma Singleton

import Quickshell
import Quickshell.Hyprland

Singleton {
    readonly property string focusedOutput: Hyprland.focusedMonitor?.name ?? ""
    readonly property int activeWorkspace: Hyprland.focusedWorkspace?.id ?? 1
    readonly property var occupied: Hyprland.workspaces.values.map(w => w.id)

    function focusWorkspace(id: int): void {
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.focus({ workspace = ${id} })`
            : `workspace ${id}`);
    }

    function logout(): void {
        Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.exit()" : "exit");
    }

    function workspacesFor(screen: var): var {
        return Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor?.name === screen.name);
    }
}
