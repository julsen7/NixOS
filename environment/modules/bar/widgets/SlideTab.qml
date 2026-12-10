import QtQuick
import QtQuick.Layouts
import qs.config

Item {
    id: root
    default property alias content: row.data
    property int edge: Qt.LeftEdge

    implicitWidth: row.implicitWidth + Theme.padding * 4
    implicitHeight: Config.bar.height

    HoverHandler { id: hover }

    Rectangle {
        width: parent.width
        height: parent.height
        y: hover.hovered ? 0 : -height
        color: Theme.surface
        bottomLeftRadius: root.edge === Qt.RightEdge ? height / 2 : 0
        bottomRightRadius: root.edge === Qt.LeftEdge ? height / 2 : 0

        Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.InOutCubic } }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: Theme.padding
        }
    }
}
