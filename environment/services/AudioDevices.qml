pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Things Quickshell's PipeWire module cannot do: profiles, ports and moving streams.
Singleton {
    id: root

    property var cards: []
    property var sinks: ({})            // node name -> { active, ports }
    property var sources: ({})
    property string error: ""

    function refresh(): void {
        list.running = true;
        sinkList.running = true;
        sourceList.running = true;
    }

    // Reassigning unchanged data would rebuild the buttons on every refresh.
    function update(name: string, value: var): void {
        if (JSON.stringify(root[name]) !== JSON.stringify(value))
            root[name] = value;
    }

    function parsePorts(output: string): var {
        const result = {};
        try {
            for (const device of JSON.parse(output)) {
                result[device.name] = {
                    active: device.active_port ?? "",
                    ports: (device.ports ?? [])
                        .filter(p => p.availability !== "not available" || p.name === device.active_port)
                        .map(p => ({ key: p.name, label: p.description }))
                };
            }
        } catch (e) {}
        return result;
    }

    function setPort(kind: string, device: string, port: string): void {
        apply.command = ["pactl", "set-" + kind + "-port", device, port];
        apply.running = true;
    }

    function setProfile(card: string, profile: string): void {
        apply.command = ["pactl", "set-card-profile", card, profile];
        apply.running = true;
    }

    function move(stream: var, target: var): void {
        const serial = target?.properties["object.serial"];
        if (serial !== undefined)
            Quickshell.execDetached(["pw-metadata", String(stream.id), "target.object", String(serial), "Spa:Id"]);
    }

    Process {
        id: list
        command: ["pactl", "-f", "json", "list", "cards"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.update("cards", JSON.parse(text).map(c => ({
                        name: c.name,
                        label: c.properties["device.description"] ?? c.name,
                        active: c.active_profile,
                        profiles: Object.entries(c.profiles)
                            .filter(([key, p]) => p.available !== false || key === c.active_profile)
                            .map(([key, p]) => ({ key: key, label: p.description }))
                    })));
                    root.error = "";
                } catch (e) {
                    root.error = "Profile nicht lesbar. Ist das Paket pulseaudio (pactl) installiert?";
                }
            }
        }
    }

    Process {
        id: sinkList
        command: ["pactl", "-f", "json", "list", "sinks"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: root.update("sinks", root.parsePorts(text))
        }
    }

    Process {
        id: sourceList
        command: ["pactl", "-f", "json", "list", "sources"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: root.update("sources", root.parsePorts(text))
        }
    }

    Process {
        id: apply
        onExited: root.refresh()
    }
}
