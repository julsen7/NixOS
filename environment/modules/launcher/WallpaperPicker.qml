pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.services

// Browsing does not change anything; click or press Enter to apply.
PathView {
    id: root

    readonly property int slot: 210

    function applyCurrent(): void {
        if (currentItem)
            Wallpapers.select(currentItem.filePath);
    }

    clip: true
    model: FolderListModel {
        folder: "file://" + Quickshell.env("HOME") + "/wallpaper"
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        showDirs: false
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
                root.currentIndex = thumb.index;
                Wallpapers.select(thumb.filePath);
            }
        }
    }
}
