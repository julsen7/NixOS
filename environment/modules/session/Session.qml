import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

Scope {
    LazyLoader {
        active: Visibility.session

        Popup {
            panelWidth: 520
            panelHeight: 70

            Row {
                anchors.centerIn: parent
                spacing: Theme.spacing

                TextButton { text: "Lock"; onClicked: Visibility.lock() }
                TextButton {
                    text: "Suspend"
                    onClicked: {
                        Visibility.lock();
                        Quickshell.execDetached(["systemctl", "suspend"]);
                    }
                }
                TextButton { text: "Log out"; onClicked: Compositor.logout() }
                TextButton { text: "Reboot"; onClicked: Quickshell.execDetached(["systemctl", "reboot"]) }
                TextButton { text: "Shut down"; onClicked: Quickshell.execDetached(["systemctl", "poweroff"]) }
            }
        }
    }
}
