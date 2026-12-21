import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

ColumnLayout {
    id: root

    required property string ssid
    // [label, eap, phase2]
    readonly property var methods: [
        ["PEAP / MSCHAPv2", "peap", "mschapv2"],
        ["TTLS / PAP", "ttls", "pap"],
        ["TTLS / MSCHAPv2", "ttls", "mschapv2"],
        ["PWD", "pwd", ""]
    ]
    property int method: 0
    property string error: ""
    // PWD proves both sides know the password; it uses no certificate.
    readonly property bool certificate: methods[method][1] !== "pwd"
    signal done()

    Layout.fillWidth: true

    function submit(): void {
        const required = certificate ? [identity, password, domain, ca] : [identity, password];
        if (required.some(field => field.text.trim() === "")) {
            error = certificate ? "Benutzerkennung, Passwort, Server-Domain und CA-Zertifikat sind Pflicht."
                : "Benutzerkennung und Passwort sind Pflicht.";
            return;
        }
        Eap.connectNetwork(ssid, {
            eap: methods[method][1],
            phase2: methods[method][2],
            identity: identity.text.trim(),
            anonymous: certificate ? anonymous.text.trim() : "",
            domain: certificate ? domain.text.trim() : "",
            caCert: certificate ? ca.text.trim() : "",
            password: password.text
        });
        password.clear();
        done();
    }

    RowLayout {
        StyledText { text: "Methode"; color: Theme.subtext }
        Repeater {
            model: root.methods
            SettingsButton {
                required property var modelData
                required property int index
                text: modelData[0]
                highlighted: root.method === index
                onClicked: root.method = index
            }
        }
    }
    InputField { id: identity; placeholder: "Benutzerkennung, z. B. ab123456@uni.de" }
    InputField { id: password; placeholder: "Passwort"; echoMode: TextInput.Password; onAccepted: root.submit() }
    InputField { id: anonymous; visible: root.certificate; placeholder: "Anonyme Identität (optional)" }
    // Checking the server name stops fake access points from collecting the password.
    InputField { id: domain; visible: root.certificate; placeholder: "Server-Domain laut Hochschule, z. B. radius.uni.de" }
    InputField { id: ca; visible: root.certificate; text: "/etc/ssl/certs/ca-certificates.crt"; placeholder: "CA-Zertifikat" }
    StyledText { visible: root.error !== ""; text: root.error; color: Theme.error }
    RowLayout {
        SettingsButton { text: "Verbinden"; onClicked: root.submit() }
        SettingsButton { text: "Abbrechen"; onClicked: root.done() }
    }
}
