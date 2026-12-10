pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.config
import qs.services

PanelWindow {
    visible: repeater.count > 0
    anchors { top: true; right: true }
    margins { top: Theme.spacing; right: Theme.spacing }
    implicitWidth: 360
    implicitHeight: Math.max(1, column.implicitHeight)
    color: "transparent"

    Column {
        id: column
        width: parent.width
        spacing: Theme.spacing

        Repeater {
            id: repeater
            model: Notifs.list
            NotificationCard {}
        }
    }
}
