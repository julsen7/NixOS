pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.components
import qs.config

SettingsPage {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: [...(adapter?.devices.values ?? [])]
    property string filter: ""
    property string wanted: ""          // MAC address we are waiting for
    property string status: ""
    property var pending: null          // device being paired from this page

    readonly property var visibleDevices: devices.filter(d =>
        (d.name + " " + d.address).toLowerCase().includes(filter.toLowerCase().replace(/-/g, ":")))
    readonly property var known: visibleDevices.filter(d => d.paired)
        .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
    // Unnamed devices only show up when searched for.
    readonly property var found: visibleDevices.filter(d => !d.paired && (d.deviceName !== "" || filter !== ""))
        .sort((a, b) => a.name.localeCompare(b.name))

    function pair(device: var): void {
        pending = device;
        device.pair();
    }

    function stopSearch(): void {
        wanted = "";
        if (adapter?.discovering)
            adapter.discovering = false;
    }

    // Accepts AA:BB:CC:DD:EE:FF, with "-" or without separators.
    function normalize(text: string): string {
        const hex = text.replace(/[:\-\s]/g, "").toUpperCase();
        return /^[0-9A-F]{12}$/.test(hex) ? hex.match(/../g).join(":") : "";
    }

    function searchAddress(text: string): void {
        const address = normalize(text);
        if (!address) {
            status = "Keine gültige MAC-Adresse.";
            return;
        }
        wanted = address;
        status = "Suche " + address + "...";
        checkWanted();
        if (wanted !== "") {
            adapter.discovering = true;
            timeout.restart();
        }
    }

    function checkWanted(): void {
        const device = wanted && devices.find(d => d.address.toUpperCase() === wanted);
        if (!device)
            return;
        wanted = "";
        status = "Gefunden: " + device.name;
        if (!device.paired)
            pair(device);
        else if (!device.connected)
            device.connect();
    }

    onDevicesChanged: checkWanted()
    onVisibleChanged: if (!visible) stopSearch()
    Component.onDestruction: stopSearch()

    Timer {
        id: timeout
        interval: 60000
        onTriggered: {
            if (root.wanted !== "")
                root.status = "Nicht gefunden. Ist das Gerät im Kopplungsmodus?";
            root.stopSearch();
        }
    }

    // After pairing: trust the device and connect right away.
    Connections {
        target: root.pending
        function onPairedChanged(): void {
            if (!root.pending.paired)
                return;
            root.pending.trusted = true;
            root.pending.connect();
            root.pending = null;
        }
    }

    SettingsGroup {
        title: "Bluetooth" + (root.adapter ? "  •  " + root.adapter.name : "")
        control: ToggleSwitch {
            enabled: root.adapter !== null
            checked: root.adapter?.enabled ?? false
            onToggled: value => root.adapter.enabled = value
        }

        StyledText {
            visible: root.adapter === null
            text: "Kein Bluetooth-Adapter"
            color: Theme.subtext
        }
        RowLayout {
            visible: root.adapter?.enabled ?? false
            spacing: Theme.padding
            StyledText { text: "Sichtbar" }
            ToggleSwitch {
                checked: root.adapter?.discoverable ?? false
                onToggled: value => root.adapter.discoverable = value
            }
            StyledText { text: "Koppelbar" }
            ToggleSwitch {
                checked: root.adapter?.pairable ?? false
                onToggled: value => root.adapter.pairable = value
            }
        }
    }

    SettingsGroup {
        visible: root.adapter?.enabled ?? false
        title: "Suchen"
        control: SettingsButton {
            text: root.adapter?.discovering ? "Suche stoppen" : "Alle suchen"
            onClicked: root.adapter.discovering ? root.stopSearch() : root.adapter.discovering = true
        }

        RowLayout {
            InputField {
                id: search
                placeholder: "Name oder MAC-Adresse"
                onTextChanged: root.filter = text.trim()
                onAccepted: root.searchAddress(text)
            }
            SettingsButton { text: "Per MAC koppeln"; onClicked: root.searchAddress(search.text) }
        }
        StyledText {
            visible: root.status !== ""
            text: root.status
            color: Theme.subtext
        }
    }

    SettingsGroup {
        visible: root.adapter?.enabled ?? false
        title: "Meine Geräte"

        StyledText {
            visible: root.known.length === 0
            text: "Keine gekoppelten Geräte"
            color: Theme.subtext
        }
        Repeater {
            model: ScriptModel { values: root.known }
            BluetoothRow { onPairRequested: device => root.pair(device) }
        }
    }

    SettingsGroup {
        visible: root.adapter?.enabled ?? false
        title: "Neue Geräte"

        StyledText {
            visible: root.found.length === 0
            text: root.adapter?.discovering ? "Suche läuft..." : "Gerät in den Kopplungsmodus bringen und suchen"
            color: Theme.subtext
        }
        Repeater {
            model: ScriptModel { values: root.found }
            BluetoothRow { onPairRequested: device => root.pair(device) }
        }
    }
}
