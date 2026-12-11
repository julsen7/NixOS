import QtQuick
import Quickshell.Services.UPower
import qs.services

StatusItem {
    readonly property UPowerDevice device: UPower.displayDevice
    readonly property int percent: Math.round((device?.percentage ?? 0) * 100)

    visible: device?.isLaptopBattery ?? false
    icon: percent < 20 ? ""
        : percent < 40 ? ""
        : percent < 60 ? ""
        : percent < 80 ? "" : ""
    label: percent + "%"
    tooltip: "Batterie: " + percent + "%"
    onClicked: Visibility.toggle("controlCenter")
}
