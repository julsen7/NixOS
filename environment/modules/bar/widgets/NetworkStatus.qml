import QtQuick
import Quickshell.Io
import qs.services

StatusItem {
    id: root

    property string speed: ""
    property real lastRx: -1
    property real lastTx: -1

    icon: Network.wired ? "󰌗" : Network.ssid ? "" : ""
    label: Network.wired ? "LAN" : Network.ssid || "Offline"
    tooltip: Network.iface ? speed || "Messe..." : "Keine Verbindung"
    onClicked: Visibility.toggle("controlCenter")

    onHoveredChanged: {
        lastRx = -1;
        speed = "";
    }

    FileView {
        id: stats
        path: "/proc/net/dev"
        onLoaded: {
            const line = text().split("\n").find(l => l.trim().startsWith(Network.iface + ":"));
            if (!line)
                return;
            const fields = line.split(":")[1].trim().split(/\s+/).map(Number);
            if (root.lastRx >= 0)
                root.speed = `↓ ${Math.round((fields[0] - root.lastRx) / 1024)} KB/s  `
                    + `↑ ${Math.round((fields[8] - root.lastTx) / 1024)} KB/s`;
            root.lastRx = fields[0];
            root.lastTx = fields[8];
        }
    }

    // Only measures while the mouse is over the item.
    Timer {
        running: root.hovered && Network.iface !== ""
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: stats.reload()
    }
}
