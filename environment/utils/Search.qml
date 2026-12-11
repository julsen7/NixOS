pragma Singleton

import Quickshell

Singleton {
    function apps(query: string, extras: var): var {
        const q = query.trim().toLowerCase();
        const matches = a => (a.name + " " + (a.genericName ?? "")).toLowerCase().includes(q);
        return [...DesktopEntries.applications.values, ...(extras ?? [])]
            .filter(matches)
            .sort((a, b) => a.name.localeCompare(b.name));
    }
}
