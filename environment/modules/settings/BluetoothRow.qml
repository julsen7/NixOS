import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config

ColumnLayout {
    id: root

    required property var modelData
    property bool expanded: false
    signal pairRequested(var device)

    Layout.fillWidth: true

    RowLayout {
        spacing: Theme.spacing

        Column {
            Layout.fillWidth: true
            StyledText {
                text: root.modelData.name
                color: root.modelData.connected ? Theme.accent : Theme.text
            }
            StyledText {
                text: root.modelData.address
                color: Theme.subtext
                font.pixelSize: 11
            }
        }
        StyledText {
            visible: root.modelData.batteryAvailable
            text: Math.round(root.modelData.battery * 100) + "%"
            color: Theme.subtext
        }
        SettingsButton {
            text: root.expanded ? "▴" : "▾"
            onClicked: root.expanded = !root.expanded
        }
        SettingsButton {
            visible: root.modelData.paired
            text: "Entkoppeln"
            onClicked: root.modelData.forget()
        }
        SettingsButton {
            text: root.modelData.pairing ? "Abbrechen"
                : root.modelData.connected ? "Trennen"
                : root.modelData.paired ? "Verbinden" : "Koppeln"
            onClicked: {
                const device = root.modelData;
                if (device.pairing)
                    device.cancelPair();
                else if (device.connected)
                    device.disconnect();
                else if (device.paired)
                    device.connect();
                else
                    root.pairRequested(device);
            }
        }
    }

    ColumnLayout {
        visible: root.expanded
        Layout.leftMargin: Theme.padding

        RowLayout {
            spacing: Theme.padding
            StyledText { text: "Vertraut" }
            ToggleSwitch {
                checked: root.modelData.trusted
                onToggled: value => root.modelData.trusted = value
            }
            StyledText { text: "Blockiert" }
            ToggleSwitch {
                checked: root.modelData.blocked
                onToggled: value => root.modelData.blocked = value
            }
            StyledText { text: "Darf aufwecken" }
            ToggleSwitch {
                checked: root.modelData.wakeAllowed
                onToggled: value => root.modelData.wakeAllowed = value
            }
        }
        SettingsButton {
            visible: root.modelData.paired
            text: "Datei senden"
            onClicked: Quickshell.execDetached(["blueman-sendto", "--device=" + root.modelData.address])
        }
        InputField {
            placeholder: "Neuer Name, mit Enter speichern"
            onAccepted: {
                if (text.trim() !== "")
                    root.modelData.name = text.trim();
                clear();
            }
        }
    }
}
