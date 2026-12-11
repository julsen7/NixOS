import Quickshell
import qs.config
import qs.services

Scope {
    LazyLoader {
        active: Visibility.settings

        FloatingWindow {
            title: "Settings"
            color: Theme.surface
            implicitWidth: 960
            implicitHeight: 680
            minimumSize: Qt.size(760, 520)
            onClosed: Visibility.settings = false

            SettingsContent { anchors.fill: parent }
        }
    }
}
