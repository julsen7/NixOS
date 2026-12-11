pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// IP details and throughput. Only measures while the settings window is open.
Singleton {
    id: root

    property var devices: []
    property var rx: []                 // bytes per second, last 60 s
    property var tx: []
    property real totalRx: 0
    property real totalTx: 0
    property var last: null
    readonly property string iface: Network.iface

    onIfaceChanged: {
        last = null;
        rx = [];
        tx = [];
    }

    function parseDevices(output: string): var {
        return output.trim().split("\n\n").map(block => {
            const d = { name: "", type: "", state: "", connection: "", mac: "", ip4: [], ip6: [], gateway: "", dns: [] };
            for (const line of block.split("\n")) {
                const split = line.indexOf(":");
                const key = line.slice(0, split).replace(/\[\d+\]$/, "");
                const value = line.slice(split + 1);
                if (key === "GENERAL.DEVICE") d.name = value;
                else if (key === "GENERAL.TYPE") d.type = value;
                else if (key === "GENERAL.STATE") d.state = value;
                else if (key === "GENERAL.CONNECTION") d.connection = value;
                else if (key === "GENERAL.HWADDR") d.mac = value;
                else if (key === "IP4.ADDRESS") d.ip4.push(value);
                else if (key === "IP4.GATEWAY") d.gateway = value;
                else if (key === "IP4.DNS") d.dns.push(value);
                else if (key === "IP6.ADDRESS" && !value.startsWith("fe80")) d.ip6.push(value);
            }
            return d;
        }).filter(d => d.state.startsWith("100") && d.type !== "loopback");
    }

    Process {
        id: info
        command: ["nmcli", "-t", "-f", "GENERAL.DEVICE,GENERAL.TYPE,GENERAL.STATE,GENERAL.CONNECTION,GENERAL.HWADDR,IP4.ADDRESS,IP4.GATEWAY,IP4.DNS,IP6.ADDRESS", "device", "show"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: root.devices = root.parseDevices(text)
        }
    }

    FileView {
        id: stats
        path: "/proc/net/dev"
        onLoaded: {
            const line = text().split("\n").find(l => l.trim().startsWith(root.iface + ":"));
            if (!line)
                return;
            const f = line.split(":")[1].trim().split(/\s+/).map(Number);
            root.totalRx = f[0];
            root.totalTx = f[8];
            if (root.last) {
                root.rx = [...root.rx, Math.max(0, f[0] - root.last[0])].slice(-60);
                root.tx = [...root.tx, Math.max(0, f[8] - root.last[8])].slice(-60);
            }
            root.last = f;
        }
    }

    Timer {
        running: Visibility.settings
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: if (root.iface !== "") stats.reload()
        onRunningChanged: if (!running) root.last = null
    }

    Timer {
        running: Visibility.settings
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: info.running = true
    }
}
