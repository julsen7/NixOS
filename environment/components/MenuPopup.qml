import QtQuick
import Quickshell
import Quickshell.Hyprland

// Popup below a bar item that closes on a click anywhere else.
PopupWindow {
    id: root

    property Item target: null
    signal dismissed()

    function toggle(item: Item): void {
        const again = visible && target === item;
        visible = false;
        if (again)
            return;
        target = item;
        visible = true;
    }

    function close(): void {
        visible = false;
    }

    anchor.item: target
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    color: "transparent"

    onVisibleChanged: {
        if (visible) {
            arm.restart();
        } else {
            arm.stop();
            grab.active = false;
            dismissed();
        }
    }

    // The grab needs the popup's surface to exist. Switching it on in the same
    // moment as `visible` can silently leave it empty, so the click-away never fires.
    Timer {
        id: arm
        interval: 50
        onTriggered: grab.active = root.visible
    }

    HyprlandFocusGrab {
        id: grab
        windows: [root]
        onCleared: root.close()
    }

    // Switching workspace also dismisses the menu.
    Connections {
        target: Hyprland
        enabled: root.visible
        ignoreUnknownSignals: true
        function onFocusedWorkspaceChanged(): void { root.close(); }
    }
}
