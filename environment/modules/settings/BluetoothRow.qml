import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config

RowLayout {
    id: root

    required property var modelData
    signal pairRequested(var device)

    Layout.fillWidth: true
    spacing: Theme.spacing

    StyledText {
        Layout.fillWidth: true
        text: root.modelData.name
        color: root.modelData.connected ? Theme.accent : Theme.text
        elide: Text.ElideRight
    }
    StyledText {
        visible: root.modelData.batteryAvailable
        text: Math.round(root.modelData.battery * 100) + "%"
        color: Theme.subtext
    }
    SettingsButton {
        visible: root.modelData.paired
        text: "Entfernen"
        onClicked: root.modelData.forget()
    }
    SettingsButton {
        text: root.modelData.pairing ? "Abbrechen"
            : root.modelData.connected ? "Trennen"
            : root.modelData.paired ? "Verbinden" : "Koppeln"
        onClicked: {
            const device = root.modelData;
            if (device.pairing) {
                device.cancelPair();
            } else if (device.connected) {
                device.disconnect();
            } else if (device.paired) {
                device.connect();
            } else {
                root.pairRequested(device);
                device.pair();
            }
        }
    }
}
