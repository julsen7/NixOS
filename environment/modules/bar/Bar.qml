import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.components
import qs.modules.bar.widgets

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: window
        required property var modelData

        screen: modelData
        anchors { top: true; left: true; right: true }
        implicitHeight: 240                 // room for the open island
        exclusiveZone: Config.bar.height
        color: "transparent"

        // Only these areas take the mouse, everything else is click-through.
        mask: Region {
            item: leftTab
            Region { item: island }
            Region { item: rightTab }
        }

        SlideTab {
            id: leftTab
            anchors.left: parent.left
            edge: Qt.LeftEdge
            pinned: controls.busy           // stay open while dragging a slider

            LeftControls {
                id: controls
                screen: window.modelData
                active: leftTab.open
            }
        }

        Flare { x: island.x + island.width; y: Theme.frameWidth; radius: island.flare }
        Flare { x: island.x - island.flare; y: Theme.frameWidth; radius: island.flare; flipX: true }

        Island {
            id: island
            z: 1
            anchors.horizontalCenter: parent.horizontalCenter

            IslandContent {}
        }

        SlideTab {
            id: rightTab
            anchors.right: parent.right
            edge: Qt.RightEdge
            pinned: tray.menuOpen || drives.menuOpen   // keep the tab while a menu is used

            Tray { id: tray }
            DriveMenu { id: drives }
            BluetoothStatus {}
            NetworkStatus {}
            Battery {}
            StatusItem {
                icon: ""
                iconColor: hovered ? Theme.error : Theme.text
                tooltip: "Sperren (Rechtsklick: Sitzungsmenü)"
                onClicked: Visibility.lock()
                onRightClicked: Visibility.toggle("session")
            }
        }
    }
}
