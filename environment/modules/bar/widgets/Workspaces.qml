pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.utils

Row {
    id: root
    required property var screen
    spacing: Theme.spacing / 2

    Repeater {
        model: ScriptModel { values: Compositor.workspacesFor(root.screen) }

        TextButton {
            required property var modelData

            text: modelData.toplevels.values
                .map(t => Icons.forApp(t.wayland?.appId)).join(" ") || modelData.id
            highlighted: modelData.active
            onClicked: Compositor.focusWorkspace(modelData.id)
        }
    }
}
