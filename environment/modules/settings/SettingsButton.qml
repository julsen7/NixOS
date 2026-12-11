import QtQuick
import qs.components
import qs.config

Rectangle {
    id: root

    property alias text: label.text
    signal clicked()

    implicitWidth: label.implicitWidth + Theme.padding * 2
    implicitHeight: 32
    radius: Theme.radius
    color: mouse.containsMouse ? Theme.accent : Theme.surface
    opacity: enabled ? 1 : 0.4

    StyledText {
        id: label
        anchors.centerIn: parent
        color: mouse.containsMouse ? Theme.surface : Theme.text
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
