import QtQuick
import Quickshell

// Verbindet die gemeinsame Orbital-Oberfläche mit der laufenden Sitzung.
Orbital {
    userName: Quickshell.env("USER") ?? ""
    onRebootClicked: Quickshell.execDetached(["systemctl", "reboot"])
    onShutdownClicked: Quickshell.execDetached(["systemctl", "poweroff"])
}
