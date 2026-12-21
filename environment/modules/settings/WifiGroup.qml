pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking as QN
import qs.components
import qs.config
import qs.services

SettingsGroup {
    id: root

    property bool pageVisible: false
    property var prompt: null           // network that is asking for a password
    property string error: ""

    // Connected first, then known, then by signal strength.
    readonly property var networks: [...(Network.wifiDevice?.networks.values ?? [])].sort((a, b) =>
        (b.connected - a.connected) || (b.known - a.known)
        || (Math.round(b.signalStrength * 4) - Math.round(a.signalStrength * 4))
        || a.name.localeCompare(b.name))

    function supportsPassword(net: var): bool {
        return [QN.WifiSecurityType.WpaPsk, QN.WifiSecurityType.Wpa2Psk, QN.WifiSecurityType.Sae].includes(net.security);
    }

    // eduroam and similar. Networks whose security NetworkManager reports as
    // Unknown (WPA2/WPA3 transition mode, for example) are treated the same way.
    function isEnterprise(net: var): bool {
        return [QN.WifiSecurityType.WpaEap, QN.WifiSecurityType.Wpa2Eap, QN.WifiSecurityType.DynamicWep,
            QN.WifiSecurityType.Unknown].includes(net.security);
    }

    function activate(net: var): void {
        error = "";
        prompt = null;
        if (net.connected)
            net.disconnect();
        else if (net.known || net.security === QN.WifiSecurityType.Open || net.security === QN.WifiSecurityType.Owe)
            net.connect();
        else if (supportsPassword(net) || isEnterprise(net))
            prompt = net;
        else
            error = "Diese Verschlüsselung (WEP, Suite B) bitte mit nmtui einrichten.";
    }

    // Scan only while the page is shown.
    Binding {
        target: Network.wifiDevice
        property: "scannerEnabled"
        value: root.pageVisible && Network.wifiEnabled
        when: Network.wifiDevice !== null
    }
    Component.onDestruction: if (Network.wifiDevice) Network.wifiDevice.scannerEnabled = false

    title: "Wi-Fi"
    control: ToggleSwitch {
        enabled: Network.wifiDevice !== null
        checked: Network.wifiEnabled
        onToggled: Network.toggleWifi()
    }

    StyledText {
        visible: text !== ""
        color: Theme.subtext
        text: !Network.wifiDevice ? "Kein WLAN-Adapter"
            : !Network.wifiEnabled ? "WLAN ist ausgeschaltet"
            : root.networks.length === 0 ? "Suche Netzwerke..." : ""
    }
    StyledText {
        visible: root.error !== ""
        text: root.error
        color: Theme.error
    }

    StyledText {
        visible: Eap.message !== ""
        Layout.fillWidth: true
        text: Eap.message
        color: Eap.failed ? Theme.error : Theme.subtext
        wrapMode: Text.Wrap
    }

    Repeater {
        model: ScriptModel { values: Network.wifiEnabled ? root.networks : [] }

        ColumnLayout {
            id: row
            required property var modelData
            Layout.fillWidth: true

            Connections {
                target: row.modelData
                function onConnectionFailed(reason): void {
                    if (root.isEnterprise(row.modelData)) {
                        // A saved profile with wrong data would be reused forever.
                        root.prompt = row.modelData;
                        root.error = "Anmeldung an " + row.modelData.name + " fehlgeschlagen. Zugangsdaten neu eingeben.";
                    } else if (reason === QN.ConnectionFailReason.NoSecrets && root.supportsPassword(row.modelData)) {
                        root.prompt = row.modelData;
                        root.error = "Passwort fehlt oder ist falsch.";
                    } else {
                        root.error = "Verbindung zu " + row.modelData.name + " fehlgeschlagen.";
                    }
                }
            }

            RowLayout {
                spacing: Theme.spacing

                StyledText {
                    Layout.fillWidth: true
                    text: row.modelData.name
                    color: row.modelData.connected ? Theme.accent : Theme.text
                    elide: Text.ElideRight
                }
                StyledText {
                    text: (row.modelData.stateChanging ? "…  " : "") + Math.round(row.modelData.signalStrength * 100) + "%"
                    color: Theme.subtext
                }
                SettingsButton {
                    visible: row.modelData.known
                    text: "Vergessen"
                    onClicked: row.modelData.forget()
                }
                SettingsButton {
                    text: row.modelData.connected ? "Trennen" : "Verbinden"
                    onClicked: root.activate(row.modelData)
                }
            }

            RowLayout {
                visible: root.prompt === row.modelData && !root.isEnterprise(row.modelData)
                onVisibleChanged: if (visible) password.focusInput()

                function submit(): void {
                    if (password.text.length < 8) {
                        root.error = "Das Passwort braucht mindestens 8 Zeichen.";
                        return;
                    }
                    root.error = "";
                    root.prompt = null;
                    row.modelData.connectWithPsk(password.text);
                    password.clear();
                }

                InputField {
                    id: password
                    placeholder: "WLAN-Passwort"
                    echoMode: TextInput.Password
                    onAccepted: parent.submit()
                }
                SettingsButton { text: "OK"; onClicked: parent.submit() }
                SettingsButton { text: "Abbrechen"; onClicked: root.prompt = null }
            }

            Loader {
                Layout.fillWidth: true
                active: root.prompt === row.modelData && root.isEnterprise(row.modelData)
                visible: active
                sourceComponent: EnterpriseForm {
                    ssid: row.modelData.name
                    onDone: root.prompt = null
                }
            }
        }
    }
}
