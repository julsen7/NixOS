import QtQuick
import Quickshell.Bluetooth
import qs.services

StatusItem {
    readonly property var connected: Bluetooth.devices.values.filter(d => d.connected)

    icon: "󰂯"
    label: connected.length
    tooltip: connected.length ? connected.map(d => d.name).join("\n") : "Keine Geräte verbunden"
    onClicked: Visibility.toggle("controlCenter")
}
