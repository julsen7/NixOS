pragma Singleton

import Quickshell

// Order matters for partial matches: "obsidian" must come before "obs".
Singleton {
    readonly property var apps: ({
        "kitty": "",
        "zen": "",
        "code": "󰨞",
        "spotify": "",
        "discord": "",
        "obsidian": "",
        "obs": "󱜠",
        "steam": "",
        "blender": "󰂫",
        "krita": "",
        "pinta": "",
        "virtual": "󰍺",
        "prism": "",
        "minecraft": "󰍳",
        "youtube": "",
        "twitch": "",
        "github": "",
        "gmail": "󰊫",
        "moodle": ""
    })

    function forApp(appId: var): string {
        const id = (appId ?? "").toLowerCase();
        const key = apps[id] ? id : Object.keys(apps).find(k => id.includes(k));
        return key ? apps[key] : "";
    }
}
