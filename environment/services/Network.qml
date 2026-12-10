pragma Singleton

import Quickshell
import Quickshell.Networking

Singleton {
    readonly property bool wifiEnabled: Networking.wifiEnabled

    function toggleWifi(): void {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }
}
