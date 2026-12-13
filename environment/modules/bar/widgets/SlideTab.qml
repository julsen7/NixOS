import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config

// A zone at the screen edge. Its tab slides in on hover.
Item {
    id: root

    default property alias content: row.data
    property int edge: Qt.LeftEdge
    property bool pinned: false
    readonly property bool open: hover.hovered || pinned
    readonly property real flare: Math.max(0, Math.min(Theme.frameRadius, height - Theme.frameRadius - Theme.frameWidth))

    implicitWidth: row.implicitWidth + Theme.padding * 4
    implicitHeight: Config.bar.height

    HoverHandler { id: hover }

    Rectangle {
        id: body
        // 0 while hidden, 1 when fully slid in; the curves grow with it.
        readonly property real shown: Math.max(0, Math.min(1, 1 + y / height))
        readonly property real curve: root.flare * shown
        width: parent.width
        height: parent.height
        y: root.open ? 0 : -height
        color: Theme.surface
        bottomLeftRadius: root.edge === Qt.RightEdge ? height / 2 : 0
        bottomRightRadius: root.edge === Qt.LeftEdge ? height / 2 : 0

        Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.InOutCubic } }

        // Beside the tab, where its side meets the top frame.
        Flare {
            x: root.edge === Qt.LeftEdge ? body.width : -radius
            y: Theme.frameWidth
            radius: body.curve
            flipX: root.edge === Qt.RightEdge
        }
        // Below the tab, where its underside meets the side frame.
        Flare {
            x: root.edge === Qt.LeftEdge ? Theme.frameWidth : body.width - Theme.frameWidth - radius
            y: body.height
            radius: body.curve
            flipX: root.edge === Qt.RightEdge
        }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: Theme.padding * 1.5
        }
    }
}
