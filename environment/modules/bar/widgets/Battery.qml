import QtQuick
import Quickshell.Services.UPower
import qs.components

StyledText {
    readonly property UPowerDevice device: UPower.displayDevice

    visible: device?.isLaptopBattery ?? false
    text: "Bat " + Math.round((device?.percentage ?? 0) * 100) + "%"
}
