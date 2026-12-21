import QtQuick
import qs.config

Rectangle {
    id: root

    property alias text: label.text
    property bool highlighted: false
    readonly property bool hovered: mouse.containsMouse
    signal clicked()

    implicitWidth: label.implicitWidth + Theme.padding * 2
    implicitHeight: label.implicitHeight + Theme.spacing
    radius: Theme.radius
    color: highlighted ? Theme.accent : mouse.containsMouse ? Theme.surfaceHigh : "transparent"

    Behavior on color { ColorAnimation { duration: Theme.animMs } }

    StyledText {
        id: label
        anchors.centerIn: parent
        color: root.highlighted ? Theme.surface : Theme.text
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
