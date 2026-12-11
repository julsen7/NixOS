pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

SettingsGroup {
    id: root

    property bool pageVisible: false
    property bool adding: false
    property string selected: ""        // uuid with the password row open

    Timer {
        running: root.pageVisible
        interval: 3000
        repeat: true
        onTriggered: Vpn.refresh()
    }

    title: "VPN"
    control: SettingsButton {
        text: root.adding ? "Schließen" : "+ Hinzufügen"
        onClicked: root.adding = !root.adding
    }

    ColumnLayout {
        visible: root.adding
        Layout.fillWidth: true

        function submit(): void {
            if (file.text.trim() === "")
                return;
            Vpn.add(file.text.trim(), user.text.trim());
        }

        InputField {
            id: file
            placeholder: "Pfad zur .conf (WireGuard) oder .ovpn (OpenVPN)"
            onAccepted: parent.submit()
        }
        RowLayout {
            InputField {
                id: user
                placeholder: "Benutzername (nur OpenVPN, optional)"
                onAccepted: parent.parent.submit()
            }
            SettingsButton {
                text: "Importieren"
                enabled: !Vpn.busy
                onClicked: parent.parent.submit()
            }
        }
    }

    StyledText {
        visible: Vpn.message !== ""
        Layout.fillWidth: true
        text: Vpn.message
        color: Vpn.failed ? Theme.error : Theme.subtext
        wrapMode: Text.Wrap
    }
    StyledText {
        visible: Vpn.connections.length === 0
        text: "Noch keine VPN-Verbindungen eingetragen"
        color: Theme.subtext
    }

    Repeater {
        model: Vpn.connections

        ColumnLayout {
            id: row
            required property var modelData
            Layout.fillWidth: true

            RowLayout {
                spacing: Theme.spacing

                StyledText {
                    Layout.fillWidth: true
                    text: row.modelData.name
                    color: row.modelData.active ? Theme.accent : Theme.text
                    elide: Text.ElideRight
                }
                StyledText {
                    text: row.modelData.type === "wireguard" ? "WireGuard" : "VPN"
                    color: Theme.subtext
                }
                SettingsButton {
                    visible: row.modelData.type === "vpn" && !row.modelData.active
                    text: "Mit Passwort"
                    onClicked: root.selected = root.selected === row.modelData.uuid ? "" : row.modelData.uuid
                }
                SettingsButton {
                    text: "Löschen"
                    enabled: !Vpn.busy
                    onClicked: Vpn.remove(row.modelData.uuid)
                }
                ToggleSwitch {
                    enabled: !Vpn.busy
                    checked: row.modelData.active
                    onToggled: value => value ? Vpn.up(row.modelData.uuid, "") : Vpn.down(row.modelData.uuid)
                }
            }

            RowLayout {
                visible: root.selected === row.modelData.uuid

                function submit(): void {
                    Vpn.up(row.modelData.uuid, secret.text);
                    secret.clear();
                    root.selected = "";
                }

                InputField {
                    id: secret
                    placeholder: "VPN-Passwort (wird nicht gespeichert)"
                    echoMode: TextInput.Password
                    onAccepted: parent.submit()
                }
                SettingsButton { text: "Verbinden"; onClicked: parent.submit() }
            }
        }
    }
}
