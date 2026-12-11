pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.services

// Browsing shows a preview. Releasing a drag or swipe, a click or Enter saves it,
// closing the picker goes back to the saved wallpaper.
PathView {
    id: root

    readonly property int slot: 210

    property bool browsing: false       // true once the user has moved
    property bool dragged: false
    property real scrolled: 0

    function applyCurrent(): void {
        swipeEnd.stop();
        previewDelay.stop();
        browsing = false;
        if (count > 0)
            Wallpapers.select(folder.get(currentIndex, "filePath"));
    }

    function step(direction: int): void {
        browsing = true;
        if (direction > 0)
            incrementCurrentIndex();
        else
            decrementCurrentIndex();
    }

    // Starts at the wallpaper that is in use.
    function showSaved(): void {
        for (let i = 0; i < count; i++) {
            if (folder.get(i, "filePath") === Wallpapers.saved) {
                currentIndex = i;
                return;
            }
        }
    }

    function reset(): void {
        swipeEnd.stop();
        previewDelay.stop();
        browsing = false;
        Wallpapers.preview = "";
    }

    clip: true
    model: FolderListModel {
        id: folder
        folder: "file://" + Quickshell.env("HOME") + "/wallpaper"
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        showDirs: false
    }

    onVisibleChanged: visible ? showSaved() : reset()
    onCountChanged: if (!browsing) showSaved()
    onCurrentIndexChanged: if (browsing) previewDelay.restart()
    onDragStarted: {
        browsing = true;
        dragged = true;
    }
    onMovementEnded: {
        if (dragged)
            applyCurrent();
        dragged = false;
    }

    // Waits a moment so that fast scrolling does not load every picture.
    Timer {
        id: previewDelay
        interval: 120
        onTriggered: Wallpapers.preview = folder.get(root.currentIndex, "filePath")
    }

    // A touchpad swipe counts as released when no more movement arrives.
    Timer {
        id: swipeEnd
        interval: 600
        onTriggered: root.applyCurrent()
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const touchpad = event.pixelDelta.x !== 0 || event.pixelDelta.y !== 0;
            const delta = Math.abs(event.angleDelta.x) > Math.abs(event.angleDelta.y)
                ? event.angleDelta.x : event.angleDelta.y;
            root.scrolled += delta;
            while (Math.abs(root.scrolled) >= 120) {
                root.step(root.scrolled > 0 ? -1 : 1);
                root.scrolled -= Math.sign(root.scrolled) * 120;
            }
            if (touchpad && root.browsing)
                swipeEnd.restart();
        }
    }

    pathItemCount: Math.max(1, Math.min(count, Math.ceil(width / slot) + 2))
    preferredHighlightBegin: 0.5
    preferredHighlightEnd: 0.5
    highlightRangeMode: PathView.StrictlyEnforceRange
    highlightMoveDuration: 250

    path: Path {
        startX: root.width / 2 - root.pathItemCount / 2 * root.slot
        startY: root.height / 2

        PathLine {
            x: root.width / 2 + root.pathItemCount / 2 * root.slot
            y: root.height / 2
        }
    }

    delegate: ClippingRectangle {
        id: thumb
        required property string filePath
        required property url fileUrl
        required property int index

        width: PathView.isCurrentItem ? 200 : 170
        height: PathView.isCurrentItem ? 120 : 90
        opacity: PathView.isCurrentItem ? 1 : 0.6
        radius: Theme.frameRadius
        color: Theme.surfaceHigh

        Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutQuart } }
        Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.OutQuart } }

        Image {
            anchors.fill: parent
            source: thumb.fileUrl
            sourceSize.width: 400           // thumbnails only, saves memory
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.browsing = false;
                root.currentIndex = thumb.index;
                root.applyCurrent();
            }
        }
    }
}
