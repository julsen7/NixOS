import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.components
import qs.config
import qs.services

SettingsPage {
    id: root

    readonly property var wired: Network.wiredDevice
    property string traffic: ""

    function formatBytes(bytes: real): string {
        return bytes > 1e9 ? (bytes / 1e9).toFixed(1) + " GB" : Math.round(bytes / 1e6) + " MB";
    }

    onVisibleChanged: if (visible) Vpn.refresh()

    // Traffic since boot, read from the kernel.
    FileView {
        id: rx
        path: root.wired ? `/sys/class/net/${root.wired.name}/statistics/rx_bytes` : ""
        printErrors: false
    }
    FileView {
        id: tx
        path: root.wired ? `/sys/class/net/${root.wired.name}/statistics/tx_bytes` : ""
        printErrors: false
    }
    Timer {
        running: root.visible && root.wired !== null
        interval: 2000
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            rx.reload();
            tx.reload();
            root.traffic = "↓ " + root.formatBytes(Number(rx.text())) + "  ↑ " + root.formatBytes(Number(tx.text()));
        }
    }

    SettingsGroup {
        title: "Ethernet"
        control: ToggleSwitch {
            enabled: root.wired !== null && root.wired.hasLink
            checked: root.wired?.connected ?? false
            onToggled: value => Network.setEthernet(value)
        }

        StyledText {
            text: !root.wired ? "Kein Ethernet-Adapter"
                : !root.wired.hasLink ? "Kein Kabel angeschlossen"
                : root.wired.connected ? "Verbunden" : "Getrennt"
            color: root.wired?.connected ? Theme.accent : Theme.subtext
        }
        StyledText {
            visible: root.wired !== null
            text: root.wired ? `${root.wired.name}  •  ${root.wired.linkSpeed} Mbit/s  •  ${root.traffic}` : ""
            color: Theme.subtext
        }
    }

    WifiGroup { pageVisible: root.visible }

    VpnGroup { pageVisible: root.visible }
}
