pragma Singleton

import Quickshell

Singleton {
    readonly property var apps: ({ "kitty": "\uf120", "spotify": "\uf1bc" })

    function forApp(appId: var): string {
        const id = (appId ?? "").toLowerCase();
        const key = Object.keys(apps).find(k => id.includes(k));
        return key ? apps[key] : "\uf2d0";
    }
}
