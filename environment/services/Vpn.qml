pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// VPN profiles are stored by NetworkManager; this only drives nmcli.
Singleton {
    id: root

    property var connections: []
    property string message: ""
    property bool failed: false
    readonly property bool busy: action.running
    property string pendingSecret: ""

    function refresh(): void {
        list.running = true;
    }

    function run(command: var, secret: string): void {
        if (action.running)
            return;
        pendingSecret = secret;
        failed = false;
        message = "Bitte warten...";
        action.command = command;
        action.stdinEnabled = true;
        action.running = true;
    }

    function up(uuid: string, password: string): void {
        const command = ["nmcli", "--wait", "30", "connection", "up", "uuid", uuid];
        if (password !== "")
            command.push("passwd-file", "/dev/stdin");
        run(command, password);
    }

    function down(uuid: string): void {
        run(["nmcli", "connection", "down", "uuid", uuid], "");
    }

    function remove(uuid: string): void {
        run(["nmcli", "connection", "delete", "uuid", uuid], "");
    }

    function add(path: string, user: string): void {
        const file = path.startsWith("~/") ? Quickshell.env("HOME") + path.slice(1) : path;
        const type = file.endsWith(".ovpn") ? "openvpn" : file.endsWith(".conf") ? "wireguard" : "";
        if (type === "") {
            failed = true;
            message = "Nur .conf (WireGuard) oder .ovpn (OpenVPN) werden unterstützt.";
            return;
        }
        // Values are passed as arguments, never pasted into the script.
        // Imported profiles must not connect on their own.
        const script = 'out=$(nmcli connection import type "$1" file "$2") || exit 1\n'
            + 'id=$(printf "%s" "$out" | sed -n "s/.*(\\([0-9a-f-]\\{36\\}\\)).*/\\1/p")\n'
            + 'nmcli connection modify uuid "$id" connection.autoconnect no || exit 1\n'
            + 'nmcli connection down uuid "$id" >/dev/null 2>&1\n'
            + 'if [ "$1" = openvpn ] && [ -n "$3" ]; then nmcli connection modify uuid "$id" +vpn.data "username=$3"; fi';
        run(["sh", "-c", script, "sh", type, file, user], "");
    }

    Process {
        id: list
        running: true
        // NAME comes last because it may contain colons.
        command: ["nmcli", "-t", "-f", "UUID,TYPE,ACTIVE,NAME", "connection", "show"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: {
                root.connections = text.trim().split("\n")
                    .map(line => line.split(":"))
                    .filter(f => f[1] === "vpn" || f[1] === "wireguard")
                    .map(f => ({
                        uuid: f[0],
                        type: f[1],
                        active: f[2] === "yes",
                        name: f.slice(3).join(":").replace(/\\(.)/g, "$1")
                    }))
                    .sort((a, b) => a.name.localeCompare(b.name));
            }
        }
    }

    Process {
        id: action
        environment: ({ LC_ALL: "C.UTF-8" })
        stderr: StdioCollector { id: errors }

        onStarted: {
            if (root.pendingSecret !== "")
                write("vpn.secrets.password:" + root.pendingSecret + "\n");
            root.pendingSecret = "";
            stdinEnabled = false;       // closes stdin
        }
        onExited: code => {
            root.failed = code !== 0;
            root.message = code === 0 ? "" : errors.text.trim() || "nmcli ist fehlgeschlagen";
            root.refresh();
        }
    }
}
