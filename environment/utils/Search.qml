pragma Singleton

import Quickshell

Singleton {
    function apps(query: string): var {
        const q = query.trim().toLowerCase();
        return DesktopEntries.applications.values
            .filter(a => a.name.toLowerCase().includes(q))
            .sort((a, b) => a.name.localeCompare(b.name));
    }
}
