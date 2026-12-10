import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.modules.bar.widgets

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: window
        required property var modelData

        screen: modelData
        anchors { top: true; left: true; right: true }
        implicitHeight: Config.bar.height
        color: Theme.surface

        Workspaces {
            anchors.left: parent.left
            anchors.leftMargin: Theme.spacing
            anchors.verticalCenter: parent.verticalCenter
        }

        Clock { anchors.centerIn: parent }

        RowLayout {
            anchors.right: parent.right
            anchors.rightMargin: Theme.spacing
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing

            Tray {}
            Volume {}
            Battery {}
        }
    }
}
