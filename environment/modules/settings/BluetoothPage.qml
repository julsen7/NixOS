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
    readonly property var known: devices.filter(d => d.paired)
        .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
    // Unnamed devices are hidden to keep the list readable.
    readonly property var found: devices.filter(d => !d.paired && d.deviceName !== "")
        .sort((a, b) => a.name.localeCompare(b.name))

    function stopSearch(): void {
        if (adapter?.discovering)
            adapter.discovering = false;
    }

    property var pending: null          // device being paired from this page

    onVisibleChanged: if (!visible) stopSearch()
    Component.onDestruction: stopSearch()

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
        title: "Bluetooth"
        control: ToggleSwitch {
            enabled: root.adapter !== null
            checked: root.adapter?.enabled ?? false
            onToggled: value => root.adapter.enabled = value
        }

        StyledText {
            text: !root.adapter ? "Kein Bluetooth-Adapter"
                : root.adapter.enabled ? "Eingeschaltet" : "Ausgeschaltet"
            color: Theme.subtext
        }
    }

    SettingsGroup {
        visible: root.adapter?.enabled ?? false
        title: "Meine Geräte"

        StyledText {
            visible: root.known.length === 0
            text: "Noch keine gekoppelten Geräte"
            color: Theme.subtext
        }
        Repeater {
            model: ScriptModel { values: root.known }
            BluetoothRow { onPairRequested: device => root.pending = device }
        }
    }

    SettingsGroup {
        visible: root.adapter?.enabled ?? false
        title: "Neue Geräte"
        control: SettingsButton {
            text: root.adapter?.discovering ? "Suche stoppen" : "Suchen"
            onClicked: root.adapter.discovering = !root.adapter.discovering
        }

        StyledText {
            visible: root.found.length === 0
            text: root.adapter?.discovering ? "Suche läuft..." : "Gerät in den Kopplungsmodus bringen und suchen"
            color: Theme.subtext
        }
        Repeater {
            model: ScriptModel { values: root.found }
            BluetoothRow { onPairRequested: device => root.pending = device }
        }
    }
}
