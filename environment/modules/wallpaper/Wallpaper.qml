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

            Image {
                id: image
                property bool loadedOnce: false

                anchors.fill: parent
                source: Wallpapers.path
                    ? "file://" + Wallpapers.path.split("/").map(encodeURIComponent).join("/")
                    : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                retainWhileLoading: true
                sourceSize.width: width * window.modelData.devicePixelRatio
                sourceSize.height: height * window.modelData.devicePixelRatio

                opacity: loadedOnce ? 1 : 0
                onStatusChanged: if (status === Image.Ready) loadedOnce = true

                Behavior on opacity {
                    NumberAnimation { duration: Theme.animMs; easing.type: Easing.OutQuart }
                }
            }
        }
    }
}
