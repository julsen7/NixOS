pragma Singleton

import Quickshell
import Quickshell.Networking

// Requires NetworkManager.
Singleton {
    readonly property bool wifiEnabled: Networking.wifiEnabled

    readonly property var active: {
        const up = Networking.devices.values.filter(d => d.connected);
        return up.find(d => d.type === DeviceType.Wired) ?? up[0] ?? null;
    }
    readonly property string iface: active?.name ?? ""
    readonly property bool wired: active?.type === DeviceType.Wired
    readonly property string ssid: active && !wired
        ? active.networks.values.find(n => n.connected)?.name ?? ""
        : ""

    readonly property var wiredDevice: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null
    readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null

    function setEthernet(on: bool): void {
        if (wiredDevice)
            Quickshell.execDetached(["nmcli", "device", on ? "connect" : "disconnect", wiredDevice.name]);
    }

    function toggleWifi(): void {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }
}
