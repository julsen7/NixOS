import QtQuick
import Quickshell
import Quickshell.Wayland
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

        Image {
            anchors.fill: parent
            source: Wallpapers.path
                ? "file://" + Wallpapers.path.split("/").map(encodeURIComponent).join("/")
                : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true   // ab Qt 6.8, verhindert Flackern beim Wechsel
            sourceSize.width: width * window.modelData.devicePixelRatio
            sourceSize.height: height * window.modelData.devicePixelRatio
        }
    }
}