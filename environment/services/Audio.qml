pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micMuted: source?.audio?.muted ?? false

    // Sets the average volume of a node and keeps the balance between its
    // channels. Assigning `volume` itself would give every channel the same value.
    function scale(node: var, target: real, limit: real): void {
        const audio = node?.audio;
        if (!audio)
            return;
        target = Math.max(0, Math.min(limit, target));
        const current = [...audio.volumes];
        const average = current.reduce((a, b) => a + b, 0) / (current.length || 1);
        if (current.length < 2 || average < 0.001) {
            audio.volume = target;
            return;
        }
        let factor = target / average;
        factor = Math.min(factor, limit / Math.max(...current));
        audio.volumes = current.map(v => v * factor);
    }

    function setVolume(v: real): void {
        if (sink?.ready && sink?.audio) {
            sink.audio.muted = false;
            scale(sink, v, 1);
        }
    }

    function toggleMute(): void {
        if (sink?.ready && sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }

    function toggleMic(): void {
        if (source?.ready && source?.audio)
            source.audio.muted = !source.audio.muted;
    }

    PwObjectTracker { objects: [root.sink, root.source] }
}
