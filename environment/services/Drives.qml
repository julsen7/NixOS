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

    // Unmounts every partition of the disk (and closes unlocked LUKS
    // containers), then powers it off so it can be unplugged. Drives that cannot
    // be powered off, such as card readers and optical drives, get their medium
    // ejected instead.
    function eject(drive: var): void {
        run(ejectScript, drive);
    }

    readonly property string ejectScript: `disk=$2
lsblk -nrpo NAME,TYPE "$disk" | tac | while read -r dev type; do
    if [ -n "$(lsblk -dnro MOUNTPOINTS "$dev")" ]; then
        udisksctl unmount -b "$dev" || exit 1
    fi
    if [ "$type" = crypt ]; then
        backing=$(lsblk -nrspo NAME "$dev" | sed -n 2p)
        udisksctl lock -b "$backing" || exit 1
    fi
done || exit 1
sync
err=$(udisksctl power-off -b "$disk" 2>&1) && exit 0
eject "$disk" || { printf "%s\\n" "$err" >&2; exit 1; }`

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
