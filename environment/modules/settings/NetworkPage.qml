import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

SettingsPage {
    id: root

    readonly property var wired: Network.wiredDevice

    onVisibleChanged: if (visible) Vpn.refresh()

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
            text: root.wired ? `${root.wired.name}  •  ${root.wired.linkSpeed} Mbit/s` : ""
            color: Theme.subtext
        }
    }

    WifiGroup { pageVisible: root.visible }

    VpnGroup { pageVisible: root.visible }

    ConnectionGroup {}

    StatisticsGroup {}
}
