pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

SettingsGroup {
    title: "Aktive Verbindungen"

    StyledText {
        visible: NetInfo.devices.length === 0
        text: "Keine aktive Verbindung"
        color: Theme.subtext
    }

    Repeater {
        model: NetInfo.devices

        ColumnLayout {
            id: device
            required property var modelData
            Layout.fillWidth: true
            spacing: 2

            StyledText {
                text: `${device.modelData.connection || device.modelData.name}  (${device.modelData.name})`
                color: Theme.accent
                font.bold: true
            }
            Repeater {
                model: [
                    ["IPv4", device.modelData.ip4.join("\n")],
                    ["IPv6", device.modelData.ip6.join("\n")],
                    ["Gateway", device.modelData.gateway],
                    ["DNS", device.modelData.dns.join("\n")],
                    ["MAC", device.modelData.mac]
                ].filter(row => row[1] !== "")

                RowLayout {
                    id: line
                    required property var modelData
                    Layout.fillWidth: true
                    StyledText { Layout.preferredWidth: 90; Layout.alignment: Qt.AlignTop; text: line.modelData[0]; color: Theme.subtext }
                    // Selectable, so addresses can be copied. Long ones break anywhere.
                    TextEdit {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: line.modelData[1]
                        readOnly: true
                        selectByMouse: true
                        wrapMode: TextEdit.WrapAnywhere
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                    }
                }
            }
        }
    }
}
