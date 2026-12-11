import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: window
        required property var modelData

        screen: modelData
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        color: Theme.surface

        ClippingRectangle {
            anchors.fill: parent
            anchors.margins: Theme.frameWidth
            radius: Theme.frameRadius
            color: "transparent"

            // Two layers: the next picture loads hidden, then fades in on top.
            Item {
                id: stage
                anchors.fill: parent

                property var current: null
                readonly property string target: Wallpapers.path
                    ? "file://" + Wallpapers.path.split("/").map(encodeURIComponent).join("/")
                    : ""

                function load(): void {
                    if (fade.running || target === "" || current?.wanted === target)
                        return;
                    const next = current === first ? second : first;
                    if (next.wanted !== target)
                        next.wanted = target;
                    else if (next.status === Image.Ready)
                        reveal(next);
                }

                function reveal(layer: var): void {
                    if (layer === current || layer.wanted !== target)
                        return;
                    if (current)
                        current.z = 0;
                    layer.z = 1;
                    layer.opacity = 0;
                    current = layer;
                    fade.layer = layer;
                    fade.start();
                }

                onTargetChanged: load()
                Component.onCompleted: load()

                component Layer: Image {
                    property string wanted: ""
                    property real ratio: 1
                    signal loaded()

                    anchors.fill: parent
                    source: wanted
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    retainWhileLoading: true
                    opacity: 0
                    sourceSize.width: width * ratio
                    sourceSize.height: height * ratio
                    onStatusChanged: if (status === Image.Ready) loaded()
                }

                Layer {
                    id: first
                    ratio: window.modelData.devicePixelRatio
                    onLoaded: stage.reveal(first)
                }
                Layer {
                    id: second
                    ratio: window.modelData.devicePixelRatio
                    onLoaded: stage.reveal(second)
                }

                ParallelAnimation {
                    id: fade
                    property var layer: first

                    NumberAnimation { target: fade.layer; property: "opacity"; from: 0; to: 1; duration: 450; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: fade.layer; property: "scale"; from: 1.08; to: 1; duration: 600; easing.type: Easing.OutCubic }

                    onFinished: {
                        (stage.current === first ? second : first).opacity = 0;
                        stage.load();       // the target may have changed meanwhile
                    }
                }
            }
        }
    }
}
