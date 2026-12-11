import QtQuick
import Quickshell
import qs.config

PopupWindow {
    id: root

    property Item target: null
    property string text: ""
    property bool shown: false

    anchor.item: target
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    visible: shown && text !== ""

    implicitWidth: label.implicitWidth + Theme.padding * 2
    implicitHeight: label.implicitHeight + Theme.padding
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        border.color: Theme.surfaceHigh
        radius: 6

        StyledText {
            id: label
            anchors.centerIn: parent
            text: root.text
        }
    }
}
