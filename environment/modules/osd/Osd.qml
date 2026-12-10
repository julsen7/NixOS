import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

Scope {
    id: root

    property bool shown: false
    property bool ready: false

    function show(): void {
        if (!ready)
            return;
        shown = true;
        hideTimer.restart();
    }

    // Ignore the initial values arriving from PipeWire at startup.
    Timer { interval: 1000; running: true; onTriggered: root.ready = true }
    Timer { id: hideTimer; interval: 1500; onTriggered: root.shown = false }

    Connections {
        target: Audio
        function onVolumeChanged(): void { root.show(); }
        function onMutedChanged(): void { root.show(); }
    }

    LazyLoader {
        active: root.shown

        PanelWindow {
            anchors.bottom: true
            margins.bottom: 80
            implicitWidth: 260
            implicitHeight: 40
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            mask: Region {} // click-through

            Rectangle {
                anchors.fill: parent
                radius: Theme.radius
                color: Theme.surface

                Meter {
                    anchors.centerIn: parent
                    value: Audio.muted ? 0 : Audio.volume
                }
            }
        }
    }
}
