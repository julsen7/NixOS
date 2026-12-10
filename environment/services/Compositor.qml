pragma Singleton

import Quickshell
import Quickshell.Hyprland

Singleton {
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
}
