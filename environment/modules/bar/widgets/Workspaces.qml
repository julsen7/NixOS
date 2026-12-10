pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.config
import qs.services

Row {
    spacing: Theme.spacing / 2

    Repeater {
        model: Config.bar.workspaces

        TextButton {
            required property int index
            readonly property int wsId: index + 1

            text: wsId
            highlighted: Compositor.activeWorkspace === wsId
            opacity: highlighted || Compositor.occupied.includes(wsId) ? 1 : 0.4
            onClicked: Compositor.focusWorkspace(wsId)
        }
    }
}
