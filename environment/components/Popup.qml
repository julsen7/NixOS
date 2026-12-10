import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// Base window for overlay panels. Escape closes it.
PanelWindow {
    id: root

    default property alias content: body.data
    property int panelWidth: 420
    property int panelHeight: 300

    implicitWidth: panelWidth
    implicitHeight: panelHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        radius: Theme.radius
        border.color: Theme.surfaceHigh

        FocusScope {
            id: body
            anchors.fill: parent
            anchors.margins: Theme.padding
            focus: true
            Keys.onEscapePressed: Visibility.closeAll()
        }
    }
}
