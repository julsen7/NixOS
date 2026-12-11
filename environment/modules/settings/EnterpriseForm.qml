import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

ColumnLayout {
    id: root

    required property string ssid
    property bool ttls: false
    property string error: ""
    signal done()

    Layout.fillWidth: true

    function submit(): void {
        if ([identity, password, domain, ca].some(field => field.text.trim() === "")) {
            error = "Benutzerkennung, Passwort, Server-Domain und CA-Zertifikat sind Pflicht.";
            return;
        }
        Eap.connectNetwork(ssid, {
            eap: ttls ? "ttls" : "peap",
            phase2: ttls ? "pap" : "mschapv2",
            identity: identity.text.trim(),
            anonymous: anonymous.text.trim(),
            domain: domain.text.trim(),
            caCert: ca.text.trim(),
            password: password.text
        });
        password.clear();
        done();
    }

    RowLayout {
        StyledText { text: "Methode"; color: Theme.subtext }
        SettingsButton { text: "PEAP / MSCHAPv2"; highlighted: !root.ttls; onClicked: root.ttls = false }
        SettingsButton { text: "TTLS / PAP"; highlighted: root.ttls; onClicked: root.ttls = true }
    }
    InputField { id: identity; placeholder: "Benutzerkennung, z. B. ab123456@uni.de" }
    InputField { id: password; placeholder: "Passwort"; echoMode: TextInput.Password; onAccepted: root.submit() }
    InputField { id: anonymous; placeholder: "Anonyme Identität (optional)" }
    // Checking the server name stops fake access points from collecting the password.
    InputField { id: domain; placeholder: "Server-Domain laut Hochschule, z. B. radius.uni.de" }
    InputField { id: ca; text: "/etc/ssl/certs/ca-certificates.crt"; placeholder: "CA-Zertifikat" }
    StyledText { visible: root.error !== ""; text: root.error; color: Theme.error }
    RowLayout {
        SettingsButton { text: "Verbinden"; onClicked: root.submit() }
        SettingsButton { text: "Abbrechen"; onClicked: root.done() }
    }
}
