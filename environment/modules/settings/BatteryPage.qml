pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.UPower
import qs.components
import qs.config

SettingsPage {
    id: root

    readonly property var battery: UPower.devices.values.find(d => d.isLaptopBattery) ?? null
    readonly property var others: UPower.devices.values.filter(d => !d.isLaptopBattery && d.isPresent && d.percentage > 0)
    readonly property int percent: Math.round((battery?.percentage ?? 0) * 100)
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging
    readonly property bool low: battery !== null && !charging && UPower.onBattery && percent <= 20
    readonly property color level: percent <= 10 ? Theme.error : low ? "#f9a825" : Theme.accent
    property int hours: 24
    property var history: []

    readonly property string status: {
        switch (battery?.state) {
        case UPowerDeviceState.Charging: return "Eingesteckt, lädt";
        case UPowerDeviceState.FullyCharged: return "Voll geladen";
        case UPowerDeviceState.PendingCharge: return "Eingesteckt, lädt nicht";
        case UPowerDeviceState.Discharging: return "Akkubetrieb";
        case UPowerDeviceState.Empty: return "Leer";
        default: return UPower.onBattery ? "Akkubetrieb" : "Eingesteckt";
        }
    }

    function duration(seconds: real): string {
        return seconds > 0 ? Math.floor(seconds / 3600) + " h " + Math.floor(seconds % 3600 / 60) + " min" : "–";
    }

    // UPower only logs changes, so each slot keeps the last known value.
    function resample(samples: var, now: real, span: real): var {
        const slots = 120;
        const sorted = samples.filter(s => s[2] !== 0).sort((a, b) => a[0] - b[0]);
        let i = 0;
        let value = null;
        const out = [];
        for (let slot = 1; slot <= slots; slot++) {
            const end = now - span + span * slot / slots;
            while (i < sorted.length && sorted[i][0] <= end)
                value = sorted[i++][1];
            out.push(value);
        }
        return out;
    }

    function refresh(): void {
        if (!battery || !battery.nativePath)
            return;
        reader.command = ["busctl", "--system", "--json=short", "call", "org.freedesktop.UPower",
            "/org/freedesktop/UPower/devices/battery_" + battery.nativePath.replace(/[^A-Za-z0-9_]/g, "_"),
            "org.freedesktop.UPower.Device", "GetHistory", "suu", "charge", String(hours * 3600), "500"];
        reader.running = true;
    }

    onVisibleChanged: if (visible) refresh()
    onHoursChanged: refresh()
    onBatteryChanged: refresh()

    Timer {
        running: root.visible
        interval: 60000
        repeat: true
        onTriggered: root.refresh()
    }

    Process {
        id: reader
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.history = root.resample(JSON.parse(text).data[0], Date.now() / 1000, root.hours * 3600);
                } catch (e) {
                    root.history = [];
                }
            }
        }
    }

    SettingsGroup {
        visible: root.battery === null
        title: "Kein Akku"
        StyledText { text: "An diesem Rechner wurde kein Akku gefunden."; color: Theme.subtext }
    }

    SettingsGroup {
        visible: root.battery !== null
        title: "Akku"

        RowLayout {
            spacing: Theme.padding * 2

            Donut {
                value: root.percent / 100
                color: root.level
            }
            ColumnLayout {
                StyledText { text: root.status; font.pixelSize: 20; font.bold: true }
                StyledText {
                    text: UPower.onBattery ? "Netzteil nicht angeschlossen" : "Netzteil angeschlossen"
                    color: Theme.subtext
                }
                StyledText {
                    visible: root.low
                    text: "⚠ Nur noch wenig Akku"
                    color: root.level
                    font.bold: true
                }
                StyledText {
                    text: root.charging ? "Voll in " + root.duration(root.battery?.timeToFull ?? 0)
                        : "Restlaufzeit " + root.duration(root.battery?.timeToEmpty ?? 0)
                }
                StyledText { text: "Leistung " + Math.abs(root.battery?.changeRate ?? 0).toFixed(1) + " W" }
                StyledText {
                    text: `Energie ${(root.battery?.energy ?? 0).toFixed(1)} / ${(root.battery?.energyCapacity ?? 0).toFixed(1)} Wh`
                }
                StyledText {
                    visible: root.battery?.healthSupported ?? false
                    text: "Zustand " + Math.round(root.battery?.healthPercentage ?? 0) + "%"
                }
            }
        }
    }

    SettingsGroup {
        visible: root.battery !== null
        title: "Verlauf"
        control: Repeater {
            model: [[3, "3 h"], [24, "24 h"], [168, "7 Tage"]]
            SettingsButton {
                required property var modelData
                text: modelData[1]
                highlighted: root.hours === modelData[0]
                onClicked: root.hours = modelData[0]
            }
        }

        LineChart {
            Layout.fillWidth: true
            implicitHeight: 180
            maxValue: 100
            series: [{ values: root.history, color: Theme.accent }]
        }
        StyledText {
            text: "Ladestand 0 bis 100 %, rechts ist jetzt"
            color: Theme.subtext
        }
    }

    SettingsGroup {
        title: "Energieprofil"

        RowLayout {
            SettingsButton {
                text: "Energiesparen"
                highlighted: PowerProfiles.profile === PowerProfile.PowerSaver
                onClicked: PowerProfiles.profile = PowerProfile.PowerSaver
            }
            SettingsButton {
                text: "Ausbalanciert"
                highlighted: PowerProfiles.profile === PowerProfile.Balanced
                onClicked: PowerProfiles.profile = PowerProfile.Balanced
            }
            SettingsButton {
                visible: PowerProfiles.hasPerformanceProfile
                text: "Leistung"
                highlighted: PowerProfiles.profile === PowerProfile.Performance
                onClicked: PowerProfiles.profile = PowerProfile.Performance
            }
        }
    }

    SettingsGroup {
        visible: root.others.length > 0
        title: "Weitere Geräte"

        Repeater {
            model: root.others
            RowLayout {
                id: other
                required property var modelData
                StyledText { Layout.fillWidth: true; text: other.modelData.model || other.modelData.nativePath }
                StyledText { text: Math.round(other.modelData.percentage * 100) + "%" }
            }
        }
    }
}
