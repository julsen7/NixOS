pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Things Quickshell's PipeWire module cannot do: card profiles and moving streams.
Singleton {
    id: root

    property var cards: []
    property string error: ""

    function refresh(): void {
        list.running = true;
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
                    root.cards = JSON.parse(text).map(c => ({
                        name: c.name,
                        label: c.properties["device.description"] ?? c.name,
                        active: c.active_profile,
                        profiles: Object.entries(c.profiles)
                            .filter(([key, p]) => p.available !== false || key === c.active_profile)
                            .map(([key, p]) => ({ key: key, label: p.description }))
                    }));
                    root.error = "";
                } catch (e) {
                    root.error = "Profile nicht lesbar. Ist das Paket pulseaudio (pactl) installiert?";
                }
            }
        }
    }

    Process {
        id: apply
        onExited: root.refresh()
    }
}
