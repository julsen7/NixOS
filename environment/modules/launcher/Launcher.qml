pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Bottom menu. Opens on hover at the screen edge or via "panels toggle launcher".
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: window
        required property var modelData

        readonly property bool forced: Visibility.launcher
            && Compositor.focusedOutput === modelData.name
        readonly property bool open: hover.hovered || forced

        screen: modelData
        anchors.bottom: true
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: Math.min(1600, modelData.width - 40)
        implicitHeight: Math.min(600, modelData.height - 80)
        color: "transparent"
        mask: Region { item: sheet }

        WlrLayershell.layer: forced ? WlrLayer.Overlay : WlrLayer.Top
        WlrLayershell.keyboardFocus: forced ? WlrKeyboardFocus.Exclusive
            : open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        Flare {
            x: sheet.x + sheet.width
            y: window.height - Theme.frameWidth - radius
            radius: sheet.flare
            flipY: true
        }
        Flare {
            x: sheet.x - radius
            y: window.height - Theme.frameWidth - radius
            radius: sheet.flare
            flipX: true
            flipY: true
        }

        LauncherSheet {
            id: sheet
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            open: window.open
            maxWidth: window.width - Theme.frameRadius * 2   // room for the curves
            maxHeight: window.height

            HoverHandler { id: hover }
        }
    }
}
