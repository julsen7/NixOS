import QtQuick
import qs.config

// Horizontal level bar. Click or drag to request a new value (0..1).
Rectangle {
    id: root

    property real value: 0
    signal moved(real value)

    implicitWidth: 200
    implicitHeight: 10
    radius: height / 2
    color: Theme.surfaceHigh

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, root.value))
        height: parent.height
        radius: parent.radius
        color: Theme.accent
    }

    MouseArea {
        anchors.fill: parent
        onPressed: event => root.moved(event.x / width)
        onPositionChanged: event => root.moved(event.x / width)
    }
}
