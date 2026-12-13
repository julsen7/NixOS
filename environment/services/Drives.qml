pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Mounted removable media. Read straight from the kernel's view, so it works
// whether or not udiskie's own tray menu lists them.
Singleton {
    id: root

    property var list: []               // [{ path, disk, name, size, mount }]
    property string error: ""
    readonly property bool busy: apply.running

    function refresh(): void {
        if (!scan.running)
            scan.running = true;
    }

    function open(drive: var): void {
        Quickshell.execDetached(["uwsm", "app", "--", "thunar", drive.mount]);
    }

    function unmount(drive: var): void {
        run('udisksctl unmount -b "$1"', drive);
    }

    // Unmounts, then powers the whole disk off so it can be unplugged.
    function eject(drive: var): void {
        run('udisksctl unmount -b "$1" && udisksctl power-off -b "$2"', drive);
    }

    function run(script: string, drive: var): void {
        if (apply.running)
            return;
        error = "";
        apply.command = ["sh", "-c", script, "sh", drive.path, drive.disk];
        apply.running = true;
    }

    function walk(nodes: var, disk: string, out: var): void {
        for (const n of nodes) {
            const top = disk || n.path;
            const mounts = (n.mountpoints ?? [n.mountpoint]).filter(m => m && (m.startsWith("/run/media/") || m.startsWith("/media/")));
            for (const mount of mounts) {
                out.push({
                    path: n.path,
                    disk: top,
                    name: n.label || mount.split("/").pop(),
                    size: Number(n.size) || 0,
                    mount: mount
                });
            }
            if (n.children)
                walk(n.children, top, out);
        }
    }

    function format(bytes: real): string {
        return bytes >= 1e12 ? (bytes / 1e12).toFixed(1) + " TB" : (bytes / 1e9).toFixed(1) + " GB";
    }

    Timer {
        running: true
        interval: 4000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: scan
        command: ["lsblk", "-J", "-b", "-o", "NAME,PATH,LABEL,SIZE,MOUNTPOINTS"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const out = [];
                    root.walk(JSON.parse(text).blockdevices ?? [], "", out);
                    // Unchanged data must not rebuild the menu.
                    if (JSON.stringify(out) !== JSON.stringify(root.list))
                        root.list = out;
                } catch (e) {}
            }
        }
    }

    Process {
        id: apply
        stderr: StdioCollector { id: errors }
        onExited: code => {
            root.error = code === 0 ? "" : errors.text.trim();
            root.refresh();
        }
    }
}
