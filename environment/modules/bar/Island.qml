import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.bar.widgets

Rectangle {
    id: root
    default property alias content: expanded.data
    readonly property bool open: hover.hovered
    // Radius of the outward curves where the island meets the frame. They only
    // fit on the straight part of the island's side.
    readonly property real flare: Math.max(0, Math.min(Theme.frameRadius, height - Theme.frameRadius - Theme.frameWidth))

    implicitWidth: open ? expanded.implicitWidth + Theme.padding * 4 : 140
    implicitHeight: open ? expanded.implicitHeight + Theme.padding * 4 : Config.bar.height
    clip: true
    color: Theme.surface
    bottomLeftRadius: Theme.frameRadius
    bottomRightRadius: Theme.frameRadius

    Behavior on implicitWidth { NumberAnimation { duration: 200; easing.type: Easing.InOutCubic } }
    Behavior on implicitHeight { NumberAnimation { duration: 200; easing.type: Easing.InOutCubic } }

    HoverHandler { id: hover }

    Clock {
        anchors.centerIn: parent
        opacity: root.open ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    ColumnLayout {
        id: expanded
        anchors.centerIn: parent
        opacity: root.open ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }
}
