import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

SettingsGroup {
    id: root

    readonly property real down: NetInfo.rx.length ? NetInfo.rx[NetInfo.rx.length - 1] : 0
    readonly property real up: NetInfo.tx.length ? NetInfo.tx[NetInfo.tx.length - 1] : 0
    readonly property real peak: Math.max(0, ...NetInfo.rx, ...NetInfo.tx)

    function format(bytes: real): string {
        if (bytes >= 1e9) return (bytes / 1e9).toFixed(2) + " GB";
        if (bytes >= 1e6) return (bytes / 1e6).toFixed(1) + " MB";
        return Math.round(bytes / 1e3) + " KB";
    }

    // Padded to a fixed width so the graph scrolls in from the right.
    function padded(values: var): var {
        return Array(Math.max(0, 60 - values.length)).fill(null).concat(values);
    }

    title: "Statistik" + (NetInfo.iface ? "  •  " + NetInfo.iface : "")

    RowLayout {
        spacing: Theme.padding * 2
        StyledText { text: "↓ " + root.format(root.down) + "/s"; color: Theme.accent; font.bold: true }
        StyledText { text: "↑ " + root.format(root.up) + "/s"; color: Theme.error; font.bold: true }
        StyledText { text: "Spitze " + root.format(root.peak) + "/s"; color: Theme.subtext }
    }
    LineChart {
        Layout.fillWidth: true
        series: [
            { values: root.padded(NetInfo.rx), color: Theme.accent },
            { values: root.padded(NetInfo.tx), color: Theme.error }
        ]
    }
    StyledText {
        text: `Letzte 60 s  •  seit Systemstart ↓ ${root.format(NetInfo.totalRx)}  ↑ ${root.format(NetInfo.totalTx)}`
        color: Theme.subtext
    }
}
