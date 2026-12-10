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
        implicitHeight: 240
        exclusiveZone: Config.bar.height
        color: "transparent"

        mask: Region {
            item: leftTab
            Region { item: island }
            Region { item: rightTab }
        }

        SlideTab {
            id: leftTab
            anchors.left: parent.left
            edge: Qt.LeftEdge

            Workspaces { screen: window.modelData }
            Volume {}
        }

        Island {
            id: island
            anchors.horizontalCenter: parent.horizontalCenter

            // Hier später Media, Kalender und Wetter einsetzen
            Clock { format: "dddd, dd. MMMM  HH:mm" }
        }

        SlideTab {
            id: rightTab
            anchors.right: parent.right
            edge: Qt.RightEdge

            Tray {}
            Battery {}
        }

        // Workspaces {
        //     anchors.left: parent.left
        //     anchors.leftMargin: Theme.spacing
        //     anchors.verticalCenter: parent.verticalCenter
        // }

        // Clock { anchors.centerIn: parent }

        // RowLayout {
        //     anchors.right: parent.right
        //     anchors.rightMargin: Theme.spacing
        //     anchors.verticalCenter: parent.verticalCenter
        //     spacing: Theme.spacing

        //     Tray {}
        //     Volume {}
        //     Battery {}
        // }
    }
}
