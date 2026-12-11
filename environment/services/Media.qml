pragma Singleton

import Quickshell
import Quickshell.Services.Mpris

// Named "Media" so it does not clash with Quickshell's own Mpris type.
Singleton {
    readonly property var player: Mpris.players.values.find(p => p.isPlaying)
        ?? Mpris.players.values[0] ?? null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle || "Keine Medien"
    readonly property string artist: player?.trackArtist || "Unbekannter Künstler"
    readonly property string artUrl: player?.trackArtUrl ?? ""

    readonly property string icon: {
        const name = ((player?.desktopEntry ?? "") + " " + (player?.identity ?? "")).toLowerCase();
        if (name.includes("spotify")) return "";
        if (name.includes("zen") || name.includes("firefox")) return "";
        if (name.includes("vlc")) return "󰕼";
        if (name.includes("mpv")) return "󰐊";
        if (name.includes("chrom")) return "";
        return "";
    }

    function previous(): void { if (player?.canGoPrevious) player.previous(); }
    function next(): void { if (player?.canGoNext) player.next(); }
    function togglePlaying(): void { if (player?.canTogglePlaying) player.togglePlaying(); }
}
