pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: peak(sink)
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micMuted: source?.audio?.muted ?? false

    // The volume of a node is its loudest channel, so that turning the balance
    // does not change the shown volume. PipeWire's `volume` is the average.
    function peak(node: var): real {
        const volumes = node?.audio?.volumes ?? [];
        return volumes.length > 0 ? Math.max(...volumes) : node?.audio?.volume ?? 0;
    }

    // Sets the loudest channel and keeps the balance between the channels.
    // Assigning `volume` itself would give every channel the same value.
    function scale(node: var, target: real, limit: real): void {
        const audio = node?.audio;
        if (!audio)
            return;
        target = Math.max(0, Math.min(limit, target));
        const current = [...audio.volumes];
        const loudest = Math.max(0, ...current);
        if (current.length < 2 || loudest < 0.001) {
            audio.volume = target;
            return;
        }
        audio.volumes = current.map(v => v * target / loudest);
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
