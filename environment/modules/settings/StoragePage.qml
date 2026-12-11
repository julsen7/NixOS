pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.components
import qs.config

SettingsPage {
    id: root

    property var volumes: []
    readonly property var system: volumes.find(v => v.mount === "/") ?? null

    function format(bytes: real): string {
        return bytes >= 1e12 ? (bytes / 1e12).toFixed(2) + " TB" : (bytes / 1e9).toFixed(1) + " GB";
    }

    function fill(v: var): real {
        return v && v.used + v.free > 0 ? v.used / (v.used + v.free) : 0;
    }

    // One entry per device; NixOS mounts some of them more than once.
    function parse(output: string): var {
        const seen = {};
        for (const line of output.trim().split("\n").slice(1)) {
            const f = line.trim().split(/\s+/);
            const v = { source: f[0], type: f[1], size: Number(f[2]), used: Number(f[3]), free: Number(f[4]), mount: f.slice(5).join(" ") };
            if (!seen[v.source] || v.mount.length < seen[v.source].mount.length)
                seen[v.source] = v;
        }
        return Object.values(seen).sort((a, b) => a.mount.localeCompare(b.mount));
    }

    onVisibleChanged: if (visible) reader.running = true

    Timer {
        running: root.visible
        interval: 10000
        repeat: true
        onTriggered: reader.running = true
    }

    Process {
        id: reader
        command: ["df", "-B1", "--local", "-x", "tmpfs", "-x", "devtmpfs", "-x", "efivarfs", "-x", "overlay", "-x", "squashfs",
            "--output=source,fstype,size,used,avail,target"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: root.volumes = root.parse(text)
        }
    }

    SettingsGroup {
        visible: root.system !== null
        title: "System"

        RowLayout {
            spacing: Theme.padding * 2

            Donut {
                value: root.fill(root.system)
                color: value > 0.9 ? Theme.error : Theme.accent
            }
            ColumnLayout {
                StyledText { text: root.format(root.system?.free ?? 0) + " frei"; font.pixelSize: 22; font.bold: true }
                StyledText { text: root.format(root.system?.used ?? 0) + " belegt von " + root.format(root.system?.size ?? 0) }
                StyledText { text: (root.system?.source ?? "") + "  •  " + (root.system?.type ?? ""); color: Theme.subtext }
            }
        }
    }

    SettingsGroup {
        title: "Alle Laufwerke"

        Repeater {
            model: root.volumes

            ColumnLayout {
                id: volume
                required property var modelData
                Layout.fillWidth: true

                RowLayout {
                    StyledText { Layout.fillWidth: true; text: volume.modelData.mount; elide: Text.ElideMiddle }
                    StyledText {
                        text: root.format(volume.modelData.used) + " / " + root.format(volume.modelData.size)
                        color: Theme.subtext
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 12
                    radius: 6
                    color: Theme.surface

                    Rectangle {
                        width: parent.width * root.fill(volume.modelData)
                        height: parent.height
                        radius: 6
                        color: root.fill(volume.modelData) > 0.9 ? Theme.error : Theme.accent
                    }
                }
            }
        }
    }
}
