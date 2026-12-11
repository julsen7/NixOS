pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// System facts and load. Only measures while the screen is locked.
Singleton {
    id: root

    readonly property string os: osFile.text().match(/^NAME="?([^"\n]*)/m)?.[1] ?? "Linux"
    readonly property string wm: Quickshell.env("XDG_CURRENT_DESKTOP") || "Hyprland"
    readonly property string user: Quickshell.env("USER") || ""

    property string uptime: "--"
    property string cpuLoad: "--"
    property string cpuTemp: "--"
    property string ramLoad: "--"
    property var lastCpu: null

    FileView { id: osFile; path: "/etc/os-release"; blockLoading: true }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: {
            const s = parseFloat(text());
            root.uptime = Math.floor(s / 3600) + "h " + Math.floor(s % 3600 / 60) + "m";
        }
    }

    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: {
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = v.reduce((a, b) => a + b, 0);
            const idle = v[3] + v[4];
            if (root.lastCpu && total > root.lastCpu.total)
                root.cpuLoad = Math.round(100 * (1 - (idle - root.lastCpu.idle) / (total - root.lastCpu.total))) + "%";
            root.lastCpu = { total: total, idle: idle };
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            const get = key => Number(text().match(new RegExp(key + ":\\s+(\\d+)"))?.[1] ?? 0);
            root.ramLoad = Math.round(100 * (1 - get("MemAvailable") / get("MemTotal"))) + "%";
        }
    }

    // The sensor path differs between machines, so look it up once.
    Process {
        running: true
        command: ["sh", "-c", "for d in /sys/class/hwmon/hwmon*; do case $(cat $d/name) in coretemp|k10temp|zenpower) echo $d/temp1_input; break;; esac; done"]
        stdout: StdioCollector {
            onStreamFinished: tempFile.path = text.trim()
        }
    }

    FileView {
        id: tempFile
        printErrors: false
        onLoaded: root.cpuTemp = Math.round(Number(text()) / 1000) + "°C"
    }

    Timer {
        running: Visibility.locked
        interval: 2000
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            uptimeFile.reload();
            statFile.reload();
            memFile.reload();
            if (tempFile.path !== "")
                tempFile.reload();
        }
    }
}
